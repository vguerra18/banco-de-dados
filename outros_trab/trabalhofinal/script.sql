/*
Trabalho final - Banco de Dados 2
Dataset: https://www.kaggle.com/datasets/nafiulislam490/bank-transaction-fraud-detection-dataset

A tabela transacao_bruta recebe o CSV sem normalizacao. Depois os dados sao
separados em tabelas de pais, cidade, cliente, categoria, metodo de pagamento,
dispositivo, tipo de fraude e transacao bancaria.
*/

DROP FUNCTION IF EXISTS fn_simula_performance();
DROP FUNCTION IF EXISTS fn_prepara_banco_fraude();
DROP FUNCTION IF EXISTS fn_prepara_banco_fraude(TEXT);

CREATE OR REPLACE FUNCTION fn_prepara_banco_fraude(p_arquivo TEXT DEFAULT NULL)
RETURNS TABLE
(
    transaction_id varchar,
    customer_id varchar,
    transaction_date date,
    transaction_time time,
    country varchar,
    city varchar,
    merchant_category varchar,
    payment_method varchar,
    device_type varchar,
    customer_age int,
    credit_score int,
    account_age_years numeric,
    account_balance numeric,
    transaction_freq_monthly int,
    transaction_amount numeric,
    distance_from_home_km numeric,
    is_fraud int,
    fraud_type varchar
)
AS $$
DECLARE
    v_arquivo TEXT := COALESCE(p_arquivo, current_setting('portfolio.csv_path', true));
BEGIN
    IF v_arquivo IS NULL OR v_arquivo = '' THEN
        RAISE EXCEPTION 'Informe p_arquivo ou configure portfolio.csv_path com o caminho do CSV no servidor.';
    END IF;
    CREATE EXTENSION IF NOT EXISTS pgcrypto;

    RAISE NOTICE 'Iniciando importacao e normalizacao do CSV...';

    DROP VIEW IF EXISTS vw_transacoes_bancarias;

    DROP TABLE IF EXISTS transacao_bancaria;
    DROP TABLE IF EXISTS cliente_aux;
    DROP TABLE IF EXISTS cliente;
    DROP TABLE IF EXISTS cidade;
    DROP TABLE IF EXISTS pais;
    DROP TABLE IF EXISTS categoria_comerciante;
    DROP TABLE IF EXISTS metodo_pagamento;
    DROP TABLE IF EXISTS tipo_dispositivo;
    DROP TABLE IF EXISTS tipo_fraude;
    DROP TABLE IF EXISTS transacao_bruta;

    CREATE TABLE transacao_bruta
    (
        transaction_id varchar(20) NOT NULL,
        customer_id varchar(20) NOT NULL,
        transaction_date date NOT NULL,
        transaction_time time NOT NULL,
        hour_of_day int NOT NULL,
        is_weekend int NOT NULL,
        is_night_transaction int NOT NULL,
        country varchar(40) NOT NULL,
        city varchar(60) NOT NULL,
        merchant_category varchar(40) NOT NULL,
        payment_method varchar(40) NOT NULL,
        device_type varchar(40) NOT NULL,
        customer_age int NOT NULL,
        credit_score int NOT NULL,
        account_age_years numeric(6,2) NOT NULL,
        account_balance numeric(12,2) NOT NULL,
        transaction_amount numeric(12,2) NOT NULL,
        num_prev_transactions int NOT NULL,
        transaction_freq_monthly int NOT NULL,
        distance_from_home_km numeric(10,2) NOT NULL,
        time_since_last_txn_hrs numeric(10,2) NOT NULL,
        is_international int NOT NULL,
        failed_attempts int NOT NULL,
        pin_changed_recently int NOT NULL,
        is_fraud int NOT NULL,
        fraud_type varchar(40) NOT NULL
    );

    EXECUTE format(
        'COPY transacao_bruta (transaction_id, customer_id, transaction_date, transaction_time,
         hour_of_day, is_weekend, is_night_transaction, country, city,
         merchant_category, payment_method, device_type, customer_age,
         credit_score, account_age_years, account_balance,
         transaction_amount, num_prev_transactions, transaction_freq_monthly,
         distance_from_home_km, time_since_last_txn_hrs, is_international,
         failed_attempts, pin_changed_recently, is_fraud, fraud_type) FROM %L WITH (FORMAT csv, HEADER true)',
        v_arquivo
    );

    RAISE NOTICE 'CSV importado. Criando indices auxiliares...';

    CREATE INDEX idx_bruta_customer_id
       ON transacao_bruta(customer_id);

    CREATE INDEX idx_bruta_localidade
       ON transacao_bruta(country, city);

    CREATE INDEX idx_bruta_categoria
       ON transacao_bruta(merchant_category);

    CREATE INDEX idx_bruta_metodo_pagamento
       ON transacao_bruta(payment_method);

    CREATE INDEX idx_bruta_dispositivo
       ON transacao_bruta(device_type);

    CREATE INDEX idx_bruta_fraude
       ON transacao_bruta(fraud_type);

    CREATE TEMPORARY TABLE cliente_aux
    (
        customer_id varchar(20) NOT NULL PRIMARY KEY,
        customer_id_hash bytea NOT NULL UNIQUE,
        customer_age int NOT NULL,
        credit_score int NOT NULL,
        account_age_years numeric(6,2) NOT NULL,
        account_balance numeric(12,2) NOT NULL,
        num_prev_transactions int NOT NULL,
        transaction_freq_monthly int NOT NULL
    );

    RAISE NOTICE 'Criando tabelas normalizadas...';

    CREATE TABLE pais
    (
        id serial NOT NULL PRIMARY KEY,
        nome varchar(40) NOT NULL UNIQUE
    );

    CREATE TABLE cidade
    (
        id serial NOT NULL PRIMARY KEY,
        nome varchar(60) NOT NULL,
        pais_id int NOT NULL REFERENCES pais(id),
        UNIQUE (nome, pais_id)
    );

    CREATE TABLE cliente
    (
        id serial NOT NULL PRIMARY KEY,
        customer_id_hash bytea NOT NULL UNIQUE,
        customer_id_crip bytea NOT NULL,
        customer_age int NOT NULL,
        credit_score_crip bytea NOT NULL,
        account_age_years_crip bytea NOT NULL,
        account_balance_crip bytea NOT NULL,
        num_prev_transactions int NOT NULL,
        transaction_freq_monthly_crip bytea NOT NULL,
        CHECK (customer_age >= 18)
    );

    CREATE TABLE categoria_comerciante
    (
        id serial NOT NULL PRIMARY KEY,
        nome varchar(40) NOT NULL UNIQUE
    );

    CREATE TABLE metodo_pagamento
    (
        id serial NOT NULL PRIMARY KEY,
        nome varchar(40) NOT NULL UNIQUE
    );

    CREATE TABLE tipo_dispositivo
    (
        id serial NOT NULL PRIMARY KEY,
        nome varchar(40) NOT NULL UNIQUE
    );

    CREATE TABLE tipo_fraude
    (
        id serial NOT NULL PRIMARY KEY,
        nome varchar(40) NOT NULL UNIQUE
    );

    CREATE TABLE transacao_bancaria
    (
        id serial NOT NULL PRIMARY KEY,
        transaction_id varchar(20) NOT NULL UNIQUE,
        cliente_id int NOT NULL,
        cidade_id int NOT NULL,
        categoria_id int NOT NULL,
        metodo_pagamento_id int NOT NULL,
        tipo_dispositivo_id int NOT NULL,
        tipo_fraude_id int NOT NULL,
        transaction_date date NOT NULL,
        transaction_time time NOT NULL,
        hour_of_day int NOT NULL,
        is_weekend int NOT NULL,
        is_night_transaction int NOT NULL,
        transaction_amount numeric(12,2) NOT NULL,
        distance_from_home_km numeric(10,2) NOT NULL,
        time_since_last_txn_hrs numeric(10,2) NOT NULL,
        is_international int NOT NULL,
        failed_attempts int NOT NULL,
        pin_changed_recently int NOT NULL,
        is_fraud int NOT NULL
    );

    INSERT INTO pais (nome)
    SELECT DISTINCT B.country
    FROM transacao_bruta B;

    INSERT INTO cidade (nome, pais_id)
    SELECT DISTINCT B.city, P.id
    FROM transacao_bruta B JOIN pais P ON (B.country = P.nome);

    INSERT INTO categoria_comerciante (nome)
    SELECT DISTINCT B.merchant_category
    FROM transacao_bruta B;

    INSERT INTO metodo_pagamento (nome)
    SELECT DISTINCT B.payment_method
    FROM transacao_bruta B;

    INSERT INTO tipo_dispositivo (nome)
    SELECT DISTINCT B.device_type
    FROM transacao_bruta B;

    INSERT INTO tipo_fraude (nome)
    SELECT DISTINCT B.fraud_type
    FROM transacao_bruta B;

    RAISE NOTICE 'Tabelas auxiliares preenchidas. Criptografando dados de clientes...';

    INSERT INTO cliente_aux
        (customer_id, customer_id_hash, customer_age, credit_score,
         account_age_years, account_balance,
         num_prev_transactions, transaction_freq_monthly)
    SELECT DISTINCT ON (B.customer_id)
        B.customer_id,
        digest(B.customer_id, 'sha256'),
        B.customer_age,
        B.credit_score,
        B.account_age_years,
        B.account_balance,
        B.num_prev_transactions,
        B.transaction_freq_monthly
    FROM transacao_bruta B
    ORDER BY B.customer_id;

    INSERT INTO cliente
        (customer_id_hash, customer_id_crip, customer_age, credit_score_crip,
         account_age_years_crip, account_balance_crip,
         num_prev_transactions, transaction_freq_monthly_crip)
    SELECT
        A.customer_id_hash,
        pgp_sym_encrypt(A.customer_id, 'chave_bd2'),
        A.customer_age,
        pgp_sym_encrypt(A.credit_score::text, 'chave_bd2'),
        pgp_sym_encrypt(A.account_age_years::text, 'chave_bd2'),
        pgp_sym_encrypt(A.account_balance::text, 'chave_bd2'),
        A.num_prev_transactions,
        pgp_sym_encrypt(A.transaction_freq_monthly::text, 'chave_bd2')
    FROM cliente_aux A;

    RAISE NOTICE 'Clientes carregados. Inserindo transacoes normalizadas...';

    INSERT INTO transacao_bancaria
        (transaction_id, cliente_id, cidade_id, categoria_id,
         metodo_pagamento_id, tipo_dispositivo_id, tipo_fraude_id,
         transaction_date, transaction_time, hour_of_day, is_weekend,
         is_night_transaction, transaction_amount,
         distance_from_home_km, time_since_last_txn_hrs,
         is_international, failed_attempts, pin_changed_recently, is_fraud)
    SELECT
        B.transaction_id,
        CL.id,
        CI.id,
        CA.id,
        MP.id,
        TD.id,
        TF.id,
        B.transaction_date,
        B.transaction_time,
        B.hour_of_day,
        B.is_weekend,
        B.is_night_transaction,
        B.transaction_amount,
        B.distance_from_home_km,
        B.time_since_last_txn_hrs,
        B.is_international,
        B.failed_attempts,
        B.pin_changed_recently,
        B.is_fraud
    FROM transacao_bruta B
    JOIN pais P ON (B.country = P.nome)
    JOIN cidade CI ON (B.city = CI.nome AND CI.pais_id = P.id)
    JOIN categoria_comerciante CA ON (B.merchant_category = CA.nome)
    JOIN metodo_pagamento MP ON (B.payment_method = MP.nome)
    JOIN tipo_dispositivo TD ON (B.device_type = TD.nome)
    JOIN tipo_fraude TF ON (B.fraud_type = TF.nome)
    JOIN cliente_aux A ON (B.customer_id = A.customer_id)
    JOIN cliente CL ON (CL.customer_id_hash = A.customer_id_hash);

    RAISE NOTICE 'Transacoes inseridas. Criando chaves estrangeiras e checks...';

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT fk_transacao_cliente
       FOREIGN KEY (cliente_id) REFERENCES cliente(id);

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT fk_transacao_cidade
       FOREIGN KEY (cidade_id) REFERENCES cidade(id);

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT fk_transacao_categoria
       FOREIGN KEY (categoria_id) REFERENCES categoria_comerciante(id);

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT fk_transacao_metodo
       FOREIGN KEY (metodo_pagamento_id) REFERENCES metodo_pagamento(id);

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT fk_transacao_dispositivo
       FOREIGN KEY (tipo_dispositivo_id) REFERENCES tipo_dispositivo(id);

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT fk_transacao_fraude
       FOREIGN KEY (tipo_fraude_id) REFERENCES tipo_fraude(id);

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT chk_transacao_hora
       CHECK (hour_of_day BETWEEN 0 AND 23);

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT chk_transacao_fim_semana
       CHECK (is_weekend IN (0, 1));

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT chk_transacao_noite
       CHECK (is_night_transaction IN (0, 1));

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT chk_transacao_internacional
       CHECK (is_international IN (0, 1));

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT chk_transacao_pin
       CHECK (pin_changed_recently IN (0, 1));

    ALTER TABLE transacao_bancaria
       ADD CONSTRAINT chk_transacao_fraude
       CHECK (is_fraud IN (0, 1));

    RAISE NOTICE 'Criando view denormalizada...';

    CREATE OR REPLACE VIEW vw_transacoes_bancarias AS
    SELECT
        T.transaction_id::varchar AS transaction_id,
        pgp_sym_decrypt(CL.customer_id_crip, 'chave_bd2')::varchar AS customer_id,
        T.transaction_date,
        T.transaction_time,
        P.nome::varchar AS country,
        CI.nome::varchar AS city,
        CA.nome::varchar AS merchant_category,
        MP.nome::varchar AS payment_method,
        TD.nome::varchar AS device_type,
        CL.customer_age,
        pgp_sym_decrypt(CL.credit_score_crip, 'chave_bd2')::int AS credit_score,
        pgp_sym_decrypt(CL.account_age_years_crip, 'chave_bd2')::numeric(6,2) AS account_age_years,
        pgp_sym_decrypt(CL.account_balance_crip, 'chave_bd2')::numeric(12,2) AS account_balance,
        pgp_sym_decrypt(CL.transaction_freq_monthly_crip, 'chave_bd2')::int AS transaction_freq_monthly,
        T.transaction_amount,
        T.distance_from_home_km,
        T.is_fraud,
        TF.nome::varchar AS fraud_type
    FROM transacao_bancaria T
    JOIN cliente CL ON (T.cliente_id = CL.id)
    JOIN cidade CI ON (T.cidade_id = CI.id)
    JOIN pais P ON (CI.pais_id = P.id)
    JOIN categoria_comerciante CA ON (T.categoria_id = CA.id)
    JOIN metodo_pagamento MP ON (T.metodo_pagamento_id = MP.id)
    JOIN tipo_dispositivo TD ON (T.tipo_dispositivo_id = TD.id)
    JOIN tipo_fraude TF ON (T.tipo_fraude_id = TF.id);

    RAISE NOTICE 'Funcao principal concluida.';

    RETURN QUERY
    SELECT
        V.transaction_id,
        V.customer_id,
        V.transaction_date,
        V.transaction_time,
        V.country,
        V.city,
        V.merchant_category,
        V.payment_method,
        V.device_type,
        V.customer_age,
        V.credit_score,
        V.account_age_years,
        V.account_balance,
        V.transaction_freq_monthly,
        V.transaction_amount,
        V.distance_from_home_km,
        V.is_fraud,
        V.fraud_type
    FROM vw_transacoes_bancarias V
    LIMIT 1000;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION fn_simula_performance()
RETURNS TABLE
(
    etapa varchar,
    operacao varchar,
    registros bigint,
    tempo_ms numeric,
    observacao varchar
)
AS $$
DECLARE
    v_inicio timestamp;
    v_fim timestamp;
    v_registros bigint;
    v_quantidade bigint;
    v_metodo_credito int;
    v_dispositivo_mobile int;
BEGIN
    CREATE EXTENSION IF NOT EXISTS pgcrypto;

    RAISE NOTICE 'Iniciando simulacao de performance...';

    DROP TABLE IF EXISTS resultado_performance;
    DROP TABLE IF EXISTS simulacao_performance;

    CREATE TABLE resultado_performance
    (
        etapa varchar(40),
        operacao varchar(40),
        registros bigint,
        tempo_ms numeric(12,2),
        observacao varchar(120)
    );

    CREATE TABLE simulacao_performance
    (
        id serial NOT NULL,
        transacao_id int NOT NULL,
        cliente_id int NOT NULL,
        metodo_pagamento_id int NOT NULL,
        tipo_dispositivo_id int NOT NULL,
        categoria_id int NOT NULL,
        ordem int NOT NULL,
        valor numeric(12,2) NOT NULL,
        data_simulada date NOT NULL,
        is_fraud int NOT NULL
    );

    RAISE NOTICE 'Inserindo 5 milhoes de registros sem indices...';

    v_inicio := clock_timestamp();

    INSERT INTO simulacao_performance
        (transacao_id, cliente_id, metodo_pagamento_id,
         tipo_dispositivo_id, categoria_id, ordem,
         valor, data_simulada, is_fraud)
    SELECT
        T.id,
        C.id,
        MP.id,
        TD.id,
        T.categoria_id,
        G.S,
        ((T.id % 100000) / 100.0)::numeric(12,2),
        T.transaction_date + G.S,
        T.is_fraud
    FROM transacao_bancaria T
    JOIN cliente C ON (T.cliente_id = C.id)
    JOIN metodo_pagamento MP ON (T.metodo_pagamento_id = MP.id)
    JOIN tipo_dispositivo TD ON (T.tipo_dispositivo_id = TD.id)
    JOIN generate_series(1, 5) G(S) ON (1 = 1);

    v_fim := clock_timestamp();

    SELECT count(*) INTO v_registros
    FROM simulacao_performance;

    INSERT INTO resultado_performance
    VALUES
    (
        'Sem indice',
        'Insercao',
        v_registros,
        EXTRACT(EPOCH FROM (v_fim - v_inicio)) * 1000,
        'Carga de 5 milhoes sem PK e sem indices'
    );

    RAISE NOTICE 'Executando busca sem indices...';

    SELECT id INTO v_metodo_credito
    FROM metodo_pagamento
    WHERE nome = 'Credit Card';

    SELECT id INTO v_dispositivo_mobile
    FROM tipo_dispositivo
    WHERE nome = 'Mobile';

    v_inicio := clock_timestamp();

    SELECT count(*) INTO v_quantidade
    FROM simulacao_performance S
    JOIN cliente C ON (S.cliente_id = C.id)
    JOIN metodo_pagamento MP ON (S.metodo_pagamento_id = MP.id)
    JOIN tipo_dispositivo TD ON (S.tipo_dispositivo_id = TD.id)
    WHERE S.is_fraud = 1
      AND S.metodo_pagamento_id = v_metodo_credito
      AND S.tipo_dispositivo_id = v_dispositivo_mobile;

    v_fim := clock_timestamp();

    INSERT INTO resultado_performance
    VALUES
    (
        'Sem indice',
        'Busca',
        v_quantidade,
        EXTRACT(EPOCH FROM (v_fim - v_inicio)) * 1000,
        'Busca usando 3 tabelas normalizadas'
    );

    RAISE NOTICE 'Criando PK e indices da tabela de simulacao...';

    ALTER TABLE simulacao_performance
        ADD CONSTRAINT pk_simulacao_performance PRIMARY KEY(id);

    CREATE INDEX ind_simulacao_cliente
       ON simulacao_performance(cliente_id);

    CREATE INDEX ind_simulacao_metodo_dispositivo
       ON simulacao_performance(metodo_pagamento_id, tipo_dispositivo_id);

    CREATE INDEX ind_simulacao_fraude
       ON simulacao_performance(is_fraud);

    CREATE INDEX ind_simulacao_busca
       ON simulacao_performance(is_fraud, metodo_pagamento_id, tipo_dispositivo_id);

    RAISE NOTICE 'Executando busca com indices...';

    v_inicio := clock_timestamp();

    SELECT count(*) INTO v_quantidade
    FROM simulacao_performance S
    JOIN cliente C ON (S.cliente_id = C.id)
    JOIN metodo_pagamento MP ON (S.metodo_pagamento_id = MP.id)
    JOIN tipo_dispositivo TD ON (S.tipo_dispositivo_id = TD.id)
    WHERE S.is_fraud = 1
      AND S.metodo_pagamento_id = v_metodo_credito
      AND S.tipo_dispositivo_id = v_dispositivo_mobile;

    v_fim := clock_timestamp();

    INSERT INTO resultado_performance
    VALUES
    (
        'Com indice',
        'Busca',
        v_quantidade,
        EXTRACT(EPOCH FROM (v_fim - v_inicio)) * 1000,
        'Mesma busca depois da criacao dos indices'
    );

    RAISE NOTICE 'Reinserindo 5 milhoes de registros com indices ativos...';

    TRUNCATE TABLE simulacao_performance RESTART IDENTITY;

    v_inicio := clock_timestamp();

    INSERT INTO simulacao_performance
        (transacao_id, cliente_id, metodo_pagamento_id,
         tipo_dispositivo_id, categoria_id, ordem,
         valor, data_simulada, is_fraud)
    SELECT
        T.id,
        C.id,
        MP.id,
        TD.id,
        T.categoria_id,
        G.S,
        ((T.id % 100000) / 100.0)::numeric(12,2),
        T.transaction_date + G.S,
        T.is_fraud
    FROM transacao_bancaria T
    JOIN cliente C ON (T.cliente_id = C.id)
    JOIN metodo_pagamento MP ON (T.metodo_pagamento_id = MP.id)
    JOIN tipo_dispositivo TD ON (T.tipo_dispositivo_id = TD.id)
    JOIN generate_series(1, 5) G(S) ON (1 = 1);

    v_fim := clock_timestamp();

    SELECT count(*) INTO v_registros
    FROM simulacao_performance;

    INSERT INTO resultado_performance
    VALUES
    (
        'Com indice',
        'Insercao',
        v_registros,
        EXTRACT(EPOCH FROM (v_fim - v_inicio)) * 1000,
        'Nova carga com PK e indices ja criados'
    );

    RAISE NOTICE 'Simulacao de performance concluida.';

    RETURN QUERY
    SELECT
        R.etapa,
        R.operacao,
        R.registros,
        R.tempo_ms,
        R.observacao
    FROM resultado_performance R
    ORDER BY R.operacao, R.etapa DESC;
END;
$$ LANGUAGE plpgsql;


SELECT *
FROM fn_prepara_banco_fraude()
LIMIT 5;

