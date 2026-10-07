-- ============================================================
-- AGENDA DA AULA - Controle de Voo (CORRIGIDO)
-- 1. Funções com parâmetros
-- 2. Objetos Temporários
-- 3. Validação de erros
-- 4. Execução de funções com argumentos
--    armazenados numa tabela de configuração
-- ============================================================


-- ============================================================
-- 1. FUNÇÕES COM PARÂMETROS
-- ============================================================

-- 1.1 Retorna cidade de moradia de uma pessoa pelo ID
CREATE OR REPLACE FUNCTION Fn_Cidade_Pessoa(p_pessoa_id INTEGER)
RETURNS VARCHAR
AS $$
DECLARE
    v_cidade VARCHAR;
BEGIN
    SELECT C.nome_cidade
      INTO v_cidade
      FROM Pessoa P
      JOIN Cidade C ON (P.cidade_codigo = C.codigo)
     WHERE P.id = p_pessoa_id;

    IF NOT FOUND THEN
        RAISE NOTICE 'Pessoa com ID % não encontrada.', p_pessoa_id;
        RETURN NULL;
    END IF;

    RETURN v_cidade;
END;
$$ LANGUAGE plpgsql;


-- 1.2 Retorna nome do aeroporto + cidade (+ país se estrangeiro)
CREATE OR REPLACE FUNCTION Fn_Info_Aeroporto(p_sigla CHAR(3))
RETURNS VARCHAR
AS $$
DECLARE
    v_nome_aeroporto VARCHAR;
    v_nome_cidade    VARCHAR;
    v_nome_pais      VARCHAR;
    v_idioma_pais    VARCHAR;
    v_resultado      VARCHAR;
BEGIN
    SELECT A.nome, C.nome_cidade, P.nome_pais, P.idioma_principal
      INTO v_nome_aeroporto, v_nome_cidade, v_nome_pais, v_idioma_pais
      FROM Aeroporto A
      JOIN Cidade C ON (A.cidade_id = C.codigo)
      JOIN Pais   P ON (C.pais_id   = P.id)
     WHERE A.sigla = UPPER(p_sigla);

    IF NOT FOUND THEN
        RAISE NOTICE 'Aeroporto "%" não encontrado.', p_sigla;
        RETURN NULL;
    END IF;

    v_resultado := v_nome_aeroporto || ' - ' || v_nome_cidade;

    -- Inclui o país apenas se não for brasileiro (idioma pt-BR)
    IF v_idioma_pais <> 'pt-BR' THEN
        v_resultado := v_resultado || ' / ' || v_nome_pais;
    END IF;

    RETURN v_resultado;
END;
$$ LANGUAGE plpgsql;


-- 1.3 Cadastra ou atualiza piloto (Pessoa + Funcionario + Piloto)
--     Retorna o pessoa_id
CREATE OR REPLACE FUNCTION Fn_Cadastra_Piloto(
    p_nome          VARCHAR,
    p_cpf           VARCHAR,
    p_data_nasc     DATE,
    p_sexo          CHAR(1),
    p_cidade_codigo INTEGER,
    p_matricula     VARCHAR,
    p_codigo_anac   VARCHAR
)
RETURNS INTEGER
AS $$
DECLARE
    v_pessoa_id INTEGER;
BEGIN
    SELECT id INTO v_pessoa_id
      FROM Pessoa
     WHERE cpf = p_cpf;

    IF FOUND THEN
        RAISE NOTICE 'CPF % já cadastrado (ID: %). Atualizando...', p_cpf, v_pessoa_id;

        UPDATE Pessoa
           SET nome          = p_nome,
               data_nasc     = p_data_nasc,
               sexo          = p_sexo,
               cidade_codigo = p_cidade_codigo
         WHERE id = v_pessoa_id;

        UPDATE Funcionario
           SET matricula = p_matricula
         WHERE pessoa_id = v_pessoa_id;

        UPDATE Piloto
           SET codigo_anac = p_codigo_anac
         WHERE pessoa_id = v_pessoa_id;

    ELSE
        RAISE NOTICE 'Novo cadastro para CPF %.', p_cpf;

        INSERT INTO Pessoa (nome, cpf, data_nasc, sexo, cidade_codigo)
        VALUES (p_nome, p_cpf, p_data_nasc, p_sexo, p_cidade_codigo)
        RETURNING id INTO v_pessoa_id;

        INSERT INTO Funcionario (pessoa_id, matricula)
        VALUES (v_pessoa_id, p_matricula);

        INSERT INTO Piloto (pessoa_id, codigo_anac)
        VALUES (v_pessoa_id, p_codigo_anac);

        RAISE NOTICE 'Piloto cadastrado com ID: %', v_pessoa_id;
    END IF;

    RETURN v_pessoa_id;
END;
$$ LANGUAGE plpgsql;


-- 1.4 Quantidade de voos recebidos por uma cidade em um período
CREATE OR REPLACE FUNCTION Fn_Qtd_Voos_Destino_Cidade(
    p_cidade_codigo INTEGER,
    p_data_inicio   DATE,
    p_data_fim      DATE
)
RETURNS INTEGER
AS $$
DECLARE
    v_quantidade INTEGER;
BEGIN
    -- -------------------------------------------------------
    -- 3. VALIDAÇÃO DE ERROS
    -- -------------------------------------------------------
    IF p_data_inicio IS NULL OR p_data_fim IS NULL THEN
        RAISE NOTICE 'Datas não podem ser nulas.';
        RETURN NULL;
    END IF;

    IF p_data_inicio > p_data_fim THEN
        RAISE NOTICE 'Data de início (%) deve ser anterior à data final (%).',
            p_data_inicio, p_data_fim;
        RETURN NULL;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Cidade WHERE codigo = p_cidade_codigo) THEN
        RAISE NOTICE 'Cidade com código % não encontrada.', p_cidade_codigo;
        RETURN NULL;
    END IF;
    -- -------------------------------------------------------

    SELECT COUNT(*)
      INTO v_quantidade
      FROM Voo V
      JOIN Aeroporto A ON (V.aeroporto_pouso = A.sigla)
      JOIN Cidade    C ON (A.cidade_id       = C.codigo)
     WHERE C.codigo = p_cidade_codigo
       AND V.data_hora_pouso BETWEEN p_data_inicio
                                 AND p_data_fim + interval '1 day' - interval '1 second';

    RETURN v_quantidade;
END;
$$ LANGUAGE plpgsql;


-- ============================================================
-- 2. OBJETOS TEMPORÁRIOS
-- Tabela temporária de configuração — existe só nesta sessão
-- ============================================================

DROP TABLE IF EXISTS Temp_Config_Consultas;

CREATE TEMPORARY TABLE Temp_Config_Consultas
(
    id              SERIAL,
    descricao       VARCHAR(100) NOT NULL,
    cidade_codigo   INTEGER      NOT NULL,
    data_inicio     DATE         NOT NULL,
    data_fim        DATE         NOT NULL
);

INSERT INTO Temp_Config_Consultas (descricao, cidade_codigo, data_inicio, data_fim)
SELECT 'Voos para ' || nome_cidade, codigo, '2020-01-01', '2025-12-31'
  FROM Cidade
 LIMIT 5;

-- Casos de erro propositais para demonstração
INSERT INTO Temp_Config_Consultas (descricao, cidade_codigo, data_inicio, data_fim)
VALUES
    ('Período inválido (erro)',     1,      '2025-12-31', '2020-01-01'),
    ('Cidade inexistente (erro)',   999999, '2020-01-01', '2025-12-31');

SELECT * FROM Temp_Config_Consultas;


-- ============================================================
-- 3. VALIDAÇÃO DE ERROS — demonstração dos casos
-- ============================================================

-- Caso 1: período invertido
SELECT Fn_Qtd_Voos_Destino_Cidade(1, '2025-12-31', '2020-01-01');

-- Caso 2: data nula
SELECT Fn_Qtd_Voos_Destino_Cidade(1, NULL, '2025-12-31');

-- Caso 3: cidade inexistente
SELECT Fn_Qtd_Voos_Destino_Cidade(999999, '2020-01-01', '2025-12-31');

-- Caso 4: aeroporto inexistente
SELECT Fn_Info_Aeroporto('ZZZ');

-- Caso 5: pessoa inexistente
SELECT Fn_Cidade_Pessoa(-1);


-- ============================================================
-- 4. EXECUÇÃO COM ARGUMENTOS DA TABELA DE CONFIGURAÇÃO
-- ============================================================

-- 4.1 Chama a função para cada linha da tabela temporária
SELECT
    T.id,
    T.descricao,
    C.nome_cidade                                                         AS cidade,
    T.data_inicio,
    T.data_fim,
    Fn_Qtd_Voos_Destino_Cidade(T.cidade_codigo, T.data_inicio, T.data_fim) AS total_voos
FROM Temp_Config_Consultas T
LEFT JOIN Cidade C ON (T.cidade_codigo = C.codigo)
ORDER BY T.id;


-- 4.2 Top 5 cidades que mais receberam voos (2020–2025)
SELECT
    C.codigo                                                               AS cidade_codigo,
    C.nome_cidade                                                          AS cidade,
    Fn_Qtd_Voos_Destino_Cidade(C.codigo, '2020-01-01', '2025-12-31')      AS total_voos_recebidos
FROM Cidade C
ORDER BY total_voos_recebidos DESC NULLS LAST
LIMIT 5;