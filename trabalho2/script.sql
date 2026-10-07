/*
Trabalho final - Banco de Dados 2

Dataset: Customer Shopping Dataset - Retail Sales Data
Link: https://www.kaggle.com/datasets/mehmettahiraslan/customer-shopping-dataset
*/

DROP FUNCTION IF EXISTS fn_simular_performance_compras(BIGINT);
DROP FUNCTION IF EXISTS fn_importar_normalizar_compras(INT);
DROP FUNCTION IF EXISTS fn_importar_normalizar_compras(INT, TEXT);

CREATE OR REPLACE FUNCTION fn_importar_normalizar_compras(
    p_limite_retorno INT DEFAULT 20,
    p_arquivo TEXT DEFAULT NULL
)
RETURNS TABLE (
    numero_nota TEXT,
    data_venda DATE,
    codigo_cliente TEXT,
    genero TEXT,
    idade INT,
    shopping TEXT,
    forma_pagamento TEXT,
    categoria TEXT,
    quantidade INT,
    preco_unitario NUMERIC(10,2),
    valor_total NUMERIC(12,2)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_chave TEXT := 'chave_bd2'; -- Chave didatica; nao usar em producao.
    v_arquivo TEXT := COALESCE(p_arquivo, current_setting('portfolio.csv_path', true));
BEGIN
    IF v_arquivo IS NULL OR v_arquivo = '' THEN
        RAISE EXCEPTION 'Informe p_arquivo ou configure portfolio.csv_path com o caminho do CSV no servidor.';
    END IF;
    CREATE EXTENSION IF NOT EXISTS pgcrypto;

    RAISE NOTICE 'Recriando tabelas e view do trabalho...';

    DROP VIEW IF EXISTS VCompras_Normalizadas CASCADE;
    DROP TABLE IF EXISTS Resultado_Performance_Compras CASCADE;
    DROP TABLE IF EXISTS Simulacao_Compras CASCADE;
    DROP TABLE IF EXISTS Temp_Base_Compras;
    DROP TABLE IF EXISTS Item_Venda CASCADE;
    DROP TABLE IF EXISTS Nota_Fiscal CASCADE;
    DROP TABLE IF EXISTS Cliente CASCADE;
    DROP TABLE IF EXISTS Categoria_Produto CASCADE;
    DROP TABLE IF EXISTS Forma_Pagamento CASCADE;
    DROP TABLE IF EXISTS Shopping CASCADE;
    DROP TABLE IF EXISTS Genero_Cliente CASCADE;
    DROP TABLE IF EXISTS Compras_Bruto CASCADE;

    CREATE TABLE Compras_Bruto (
        id_bruto serial PRIMARY KEY,
        invoice_no varchar(20) NOT NULL,
        customer_id varchar(20) NOT NULL,
        gender varchar(20) NOT NULL,
        age varchar(10) NOT NULL,
        category varchar(50) NOT NULL,
        quantity varchar(10) NOT NULL,
        price varchar(20) NOT NULL,
        payment_method varchar(30) NOT NULL,
        invoice_date varchar(15) NOT NULL,
        shopping_mall varchar(80) NOT NULL
    );

    RAISE NOTICE 'Importando dados do CSV para a tabela bruta...';

    EXECUTE format(
        'COPY Compras_Bruto(invoice_no, customer_id, gender, age, category, quantity, price, payment_method, invoice_date, shopping_mall) FROM %L WITH (FORMAT csv, HEADER true)',
        v_arquivo
    );

    RAISE NOTICE 'Tratando espacos e formatos dos campos importados...';

    UPDATE Compras_Bruto
    SET invoice_no = trim(invoice_no),
        customer_id = trim(customer_id),
        gender = trim(gender),
        age = trim(age),
        category = trim(category),
        quantity = trim(quantity),
        price = replace(trim(price), ',', '.'),
        payment_method = trim(payment_method),
        invoice_date = trim(invoice_date),
        shopping_mall = trim(shopping_mall);

    RAISE NOTICE 'Criando tabelas normalizadas...';

    CREATE TABLE Genero_Cliente (
        id_genero serial PRIMARY KEY,
        descricao_hash text NOT NULL UNIQUE,
        descricao_criptografada bytea NOT NULL
    );

    CREATE TABLE Shopping (
        id_shopping serial PRIMARY KEY,
        nome_hash text NOT NULL UNIQUE,
        nome_criptografado bytea NOT NULL
    );

    CREATE TABLE Forma_Pagamento (
        id_forma_pagamento serial PRIMARY KEY,
        descricao_hash text NOT NULL UNIQUE,
        descricao_criptografada bytea NOT NULL
    );

    CREATE TABLE Categoria_Produto (
        id_categoria serial PRIMARY KEY,
        nome_hash text NOT NULL UNIQUE,
        nome_criptografado bytea NOT NULL,
        preco_unitario numeric(10,2) NOT NULL CHECK (preco_unitario >= 0)
    );

    CREATE TABLE Cliente (
        id_cliente serial PRIMARY KEY,
        codigo_cliente_hash text NOT NULL UNIQUE,
        codigo_cliente_criptografado bytea NOT NULL,
        idade_criptografada bytea NOT NULL,
        id_genero int NOT NULL REFERENCES Genero_Cliente(id_genero)
    );

    CREATE TABLE Nota_Fiscal (
        id_nota serial PRIMARY KEY,
        numero_nota_hash text NOT NULL UNIQUE,
        numero_nota_criptografado bytea NOT NULL,
        data_venda date NOT NULL,
        id_cliente int NOT NULL REFERENCES Cliente(id_cliente),
        id_shopping int NOT NULL REFERENCES Shopping(id_shopping),
        id_forma_pagamento int NOT NULL REFERENCES Forma_Pagamento(id_forma_pagamento)
    );

    CREATE TABLE Item_Venda (
        id_item serial PRIMARY KEY,
        id_nota int NOT NULL REFERENCES Nota_Fiscal(id_nota),
        id_categoria int NOT NULL REFERENCES Categoria_Produto(id_categoria),
        quantidade int NOT NULL CHECK (quantidade > 0),
        UNIQUE (id_nota, id_categoria)
    );

    RAISE NOTICE 'Preenchendo tabelas auxiliares com dados criptografados...';

    INSERT INTO Genero_Cliente(descricao_hash, descricao_criptografada)
    SELECT encode(digest(gender, 'sha256'), 'hex'), pgp_sym_encrypt(gender, v_chave)
    FROM (SELECT DISTINCT gender FROM Compras_Bruto) X;

    INSERT INTO Shopping(nome_hash, nome_criptografado)
    SELECT encode(digest(shopping_mall, 'sha256'), 'hex'), pgp_sym_encrypt(shopping_mall, v_chave)
    FROM (SELECT DISTINCT shopping_mall FROM Compras_Bruto) X;

    INSERT INTO Forma_Pagamento(descricao_hash, descricao_criptografada)
    SELECT encode(digest(payment_method, 'sha256'), 'hex'), pgp_sym_encrypt(payment_method, v_chave)
    FROM (SELECT DISTINCT payment_method FROM Compras_Bruto) X;

    INSERT INTO Categoria_Produto(nome_hash, nome_criptografado, preco_unitario)
    SELECT encode(digest(category, 'sha256'), 'hex'),
           pgp_sym_encrypt(category, v_chave),
           round(max(price::numeric / quantity::numeric), 2)
    FROM Compras_Bruto
    GROUP BY category;

    INSERT INTO Cliente(codigo_cliente_hash, codigo_cliente_criptografado, idade_criptografada, id_genero)
    SELECT encode(digest(X.customer_id, 'sha256'), 'hex'),
           pgp_sym_encrypt(X.customer_id, v_chave),
           pgp_sym_encrypt(X.age, v_chave),
           G.id_genero
    FROM (
        SELECT customer_id, min(gender) AS gender, min(age) AS age
        FROM Compras_Bruto
        GROUP BY customer_id
    ) X
    JOIN Genero_Cliente G ON G.descricao_hash = encode(digest(X.gender, 'sha256'), 'hex');

    INSERT INTO Nota_Fiscal(numero_nota_hash, numero_nota_criptografado, data_venda, id_cliente, id_shopping, id_forma_pagamento)
    SELECT encode(digest(X.invoice_no, 'sha256'), 'hex'),
           pgp_sym_encrypt(X.invoice_no, v_chave),
           to_date(X.invoice_date, 'DD/MM/YYYY'),
           C.id_cliente,
           S.id_shopping,
           F.id_forma_pagamento
    FROM (
        SELECT invoice_no, min(customer_id) AS customer_id, min(invoice_date) AS invoice_date,
               min(shopping_mall) AS shopping_mall, min(payment_method) AS payment_method
        FROM Compras_Bruto
        GROUP BY invoice_no
    ) X
    JOIN Cliente C ON C.codigo_cliente_hash = encode(digest(X.customer_id, 'sha256'), 'hex')
    JOIN Shopping S ON S.nome_hash = encode(digest(X.shopping_mall, 'sha256'), 'hex')
    JOIN Forma_Pagamento F ON F.descricao_hash = encode(digest(X.payment_method, 'sha256'), 'hex');

    INSERT INTO Item_Venda(id_nota, id_categoria, quantidade)
    SELECT N.id_nota, C.id_categoria, B.quantity::int
    FROM Compras_Bruto B
    JOIN Nota_Fiscal N ON N.numero_nota_hash = encode(digest(B.invoice_no, 'sha256'), 'hex')
    JOIN Categoria_Produto C ON C.nome_hash = encode(digest(B.category, 'sha256'), 'hex');

    RAISE NOTICE 'Criando indices e view denormalizada...';

    CREATE INDEX Indice_Cliente_Genero ON Cliente(id_genero);
    CREATE INDEX Indice_Nota_Cliente ON Nota_Fiscal(id_cliente);
    CREATE INDEX Indice_Nota_Data ON Nota_Fiscal(data_venda);
    CREATE INDEX Indice_Nota_Shopping ON Nota_Fiscal(id_shopping);
    CREATE INDEX Indice_Item_Nota ON Item_Venda(id_nota);
    CREATE INDEX Indice_Item_Categoria ON Item_Venda(id_categoria);

    CREATE OR REPLACE VIEW VCompras_Normalizadas AS
    SELECT
        pgp_sym_decrypt(N.numero_nota_criptografado, 'chave_bd2') AS numero_nota,
        N.data_venda,
        pgp_sym_decrypt(CL.codigo_cliente_criptografado, 'chave_bd2') AS codigo_cliente,
        pgp_sym_decrypt(G.descricao_criptografada, 'chave_bd2') AS genero,
        pgp_sym_decrypt(CL.idade_criptografada, 'chave_bd2')::int AS idade,
        pgp_sym_decrypt(S.nome_criptografado, 'chave_bd2') AS shopping,
        pgp_sym_decrypt(F.descricao_criptografada, 'chave_bd2') AS forma_pagamento,
        pgp_sym_decrypt(C.nome_criptografado, 'chave_bd2') AS categoria,
        I.quantidade,
        C.preco_unitario,
        (I.quantidade * C.preco_unitario)::numeric(12,2) AS valor_total
    FROM Item_Venda I
    JOIN Nota_Fiscal N ON I.id_nota = N.id_nota
    JOIN Cliente CL ON N.id_cliente = CL.id_cliente
    JOIN Genero_Cliente G ON CL.id_genero = G.id_genero
    JOIN Shopping S ON N.id_shopping = S.id_shopping
    JOIN Forma_Pagamento F ON N.id_forma_pagamento = F.id_forma_pagamento
    JOIN Categoria_Produto C ON I.id_categoria = C.id_categoria;

    RETURN QUERY
    SELECT *
    FROM VCompras_Normalizadas V
    ORDER BY V.data_venda, V.numero_nota
    LIMIT COALESCE(p_limite_retorno, 2147483647);
END;
$$;

CREATE OR REPLACE FUNCTION fn_simular_performance_compras(
    p_minimo_registros BIGINT DEFAULT 5000000
)
RETURNS TABLE (
    etapa TEXT,
    operacao TEXT,
    quantidade_registros BIGINT,
    repeticoes_base INT,
    tempo_ms NUMERIC(15,3),
    observacao TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_inicio timestamp;
    v_fim timestamp;
    v_base BIGINT;
    v_qtd BIGINT;
    v_rep INT;
    v_total NUMERIC(18,2);
    v_categoria_clothing INT;
    v_shopping_kanyon INT;
    v_forma_credito INT;
BEGIN
    IF p_minimo_registros < 5000000 THEN
        p_minimo_registros := 5000000;
    END IF;

    RAISE NOTICE 'Preparando tabelas para simulacao de performance...';

    DROP TABLE IF EXISTS Resultado_Performance_Compras CASCADE;
    DROP TABLE IF EXISTS Simulacao_Compras CASCADE;
    DROP TABLE IF EXISTS Temp_Base_Compras;

    CREATE TABLE Resultado_Performance_Compras (
        id_resultado serial PRIMARY KEY,
        etapa varchar(40) NOT NULL,
        operacao varchar(40) NOT NULL,
        quantidade_registros bigint NOT NULL,
        repeticoes_base int NOT NULL,
        tempo_ms numeric(15,3) NOT NULL,
        observacao text NOT NULL
    );

    CREATE TABLE Simulacao_Compras (
        id_simulacao bigserial NOT NULL,
        id_nota_origem int NOT NULL,
        id_cliente int NOT NULL,
        id_shopping int NOT NULL,
        id_forma_pagamento int NOT NULL,
        id_categoria int NOT NULL,
        data_venda date NOT NULL,
        quantidade int NOT NULL,
        preco_unitario numeric(10,2) NOT NULL,
        valor_total numeric(12,2) NOT NULL,
        lote int NOT NULL
    );

    CREATE TEMPORARY TABLE Temp_Base_Compras AS
    SELECT N.id_nota AS id_nota_origem,
           N.id_cliente,
           N.id_shopping,
           N.id_forma_pagamento,
           I.id_categoria,
           N.data_venda,
           I.quantidade,
           CA.preco_unitario,
           (I.quantidade * CA.preco_unitario)::numeric(12,2) AS valor_total
    FROM Item_Venda I
    JOIN Nota_Fiscal N ON I.id_nota = N.id_nota
    JOIN Categoria_Produto CA ON I.id_categoria = CA.id_categoria;

    SELECT count(*) INTO v_base FROM Temp_Base_Compras;
    IF v_base = 0 THEN
        RAISE EXCEPTION 'Importe os dados de compras antes de executar a simulacao.';
    END IF;
    v_rep := ceiling(p_minimo_registros::numeric / v_base::numeric)::int;

    SELECT id_categoria INTO v_categoria_clothing
    FROM Categoria_Produto
    WHERE nome_hash = encode(digest('Clothing', 'sha256'), 'hex');

    SELECT id_shopping INTO v_shopping_kanyon
    FROM Shopping
    WHERE nome_hash = encode(digest('Kanyon', 'sha256'), 'hex');

    SELECT id_forma_pagamento INTO v_forma_credito
    FROM Forma_Pagamento
    WHERE descricao_hash = encode(digest('Credit Card', 'sha256'), 'hex');

    RAISE NOTICE 'Inserindo dados de simulacao sem indices...';

    v_inicio := clock_timestamp();
    INSERT INTO Simulacao_Compras
        (id_nota_origem, id_cliente, id_shopping, id_forma_pagamento,
         id_categoria, data_venda, quantidade,
         preco_unitario, valor_total, lote)
    SELECT B.*, GS.lote
    FROM Temp_Base_Compras B
    CROSS JOIN generate_series(1, v_rep) AS GS(lote);
    v_fim := clock_timestamp();

    SELECT count(*) INTO v_qtd FROM Simulacao_Compras;
    INSERT INTO Resultado_Performance_Compras(etapa, operacao, quantidade_registros, repeticoes_base, tempo_ms, observacao)
    VALUES ('SEM_INDICES', 'INSERCAO', v_qtd, v_rep, extract(epoch from (v_fim - v_inicio)) * 1000,
            'Carga inicial sem chave primaria e sem indices na tabela de simulacao.');

    RAISE NOTICE 'Executando busca sem indices...';

    v_inicio := clock_timestamp();
    SELECT coalesce(sum(valor_total), 0) INTO v_total
    FROM Simulacao_Compras
    WHERE data_venda BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
      AND id_categoria = v_categoria_clothing
      AND id_shopping = v_shopping_kanyon
      AND id_forma_pagamento = v_forma_credito
      AND valor_total >= 1000;
    v_fim := clock_timestamp();

    INSERT INTO Resultado_Performance_Compras(etapa, operacao, quantidade_registros, repeticoes_base, tempo_ms, observacao)
    VALUES ('SEM_INDICES', 'BUSCA', v_qtd, v_rep, extract(epoch from (v_fim - v_inicio)) * 1000,
            'Busca por categoria, shopping, forma de pagamento, data e valor sem indices.');

    TRUNCATE TABLE Simulacao_Compras RESTART IDENTITY;

    RAISE NOTICE 'Criando chave primaria e indices para nova simulacao...';

    ALTER TABLE Simulacao_Compras
        ADD CONSTRAINT PK_Simulacao_Compras PRIMARY KEY(id_simulacao);

    CREATE INDEX Indice_Simulacao_Data_Categoria ON Simulacao_Compras(data_venda, id_categoria);
    CREATE INDEX Indice_Simulacao_Shopping_Pagamento ON Simulacao_Compras(id_shopping, id_forma_pagamento);
    CREATE INDEX Indice_Simulacao_Valor_Total ON Simulacao_Compras(valor_total);
    CREATE INDEX Indice_Simulacao_Busca_Composta ON Simulacao_Compras(id_categoria, id_shopping, id_forma_pagamento, data_venda, valor_total);

    RAISE NOTICE 'Inserindo dados de simulacao com indices...';

    v_inicio := clock_timestamp();
    INSERT INTO Simulacao_Compras
        (id_nota_origem, id_cliente, id_shopping, id_forma_pagamento,
         id_categoria, data_venda, quantidade,
         preco_unitario, valor_total, lote)
    SELECT B.*, GS.lote
    FROM Temp_Base_Compras B
    CROSS JOIN generate_series(1, v_rep) AS GS(lote);
    v_fim := clock_timestamp();

    SELECT count(*) INTO v_qtd FROM Simulacao_Compras;
    INSERT INTO Resultado_Performance_Compras(etapa, operacao, quantidade_registros, repeticoes_base, tempo_ms, observacao)
    VALUES ('COM_INDICES', 'INSERCAO', v_qtd, v_rep, extract(epoch from (v_fim - v_inicio)) * 1000,
            'Nova carga com chave primaria e indices ja criados.');

    ANALYZE Simulacao_Compras;

    RAISE NOTICE 'Executando busca com indices...';

    v_inicio := clock_timestamp();
    SELECT coalesce(sum(valor_total), 0) INTO v_total
    FROM Simulacao_Compras
    WHERE data_venda BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
      AND id_categoria = v_categoria_clothing
      AND id_shopping = v_shopping_kanyon
      AND id_forma_pagamento = v_forma_credito
      AND valor_total >= 1000;
    v_fim := clock_timestamp();

    INSERT INTO Resultado_Performance_Compras(etapa, operacao, quantidade_registros, repeticoes_base, tempo_ms, observacao)
    VALUES ('COM_INDICES', 'BUSCA', v_qtd, v_rep, extract(epoch from (v_fim - v_inicio)) * 1000,
            'Mesma busca depois da criacao da chave primaria e dos indices.');

    RETURN QUERY
    SELECT R.etapa::text,
           R.operacao::text,
           R.quantidade_registros,
           R.repeticoes_base,
           R.tempo_ms,
           R.observacao::text
    FROM Resultado_Performance_Compras R
    ORDER BY CASE R.operacao WHEN 'INSERCAO' THEN 1 WHEN 'BUSCA' THEN 2 ELSE 3 END,
             CASE R.etapa WHEN 'SEM_INDICES' THEN 1 WHEN 'COM_INDICES' THEN 2 ELSE 3 END;
END;
$$;

SELECT *
FROM fn_importar_normalizar_compras(20);

