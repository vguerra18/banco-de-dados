-- EXERCÍCIO 1
-- Recebe o ID de uma pessoa.
-- Se inválido, exibe mensagem.
-- Retorna a cidade de moradia da pessoa.

CREATE OR REPLACE FUNCTION Fn_Cidade_Pessoa(p_pessoa_id INTEGER)
RETURNS VARCHAR
AS $$
DECLARE
    v_cidade VARCHAR;
BEGIN
    SELECT C.nome
      INTO v_cidade
      FROM Pessoa P
      JOIN Cidade C ON (P.cidade_codigo = C.codigo)
     WHERE P.id = p_pessoa_id;

    IF NOT FOUND THEN
        RAISE NOTICE 'Pessoa com ID % não encontrada ou ID inválido.', p_pessoa_id;
        RETURN NULL;
    END IF;

    RETURN v_cidade;
END;
$$ LANGUAGE plpgsql;

-- EXERCÍCIO 2
-- Recebe a sigla de um aeroporto.
-- Se inexistente, exibe mensagem.
-- Retorna: nome do aeroporto + nome da cidade.
-- Se não for brasileiro, inclui também o país.

CREATE OR REPLACE FUNCTION Fn_Info_Aeroporto(p_sigla CHAR(3))
RETURNS VARCHAR
AS $$
DECLARE
    v_nome_aeroporto  VARCHAR;
    v_nome_cidade     VARCHAR;
    v_nome_pais       VARCHAR;
    v_sigla_pais      VARCHAR;
    v_resultado       VARCHAR;
BEGIN
    SELECT A.nome, C.nome, P.nome, P.sigla
      INTO v_nome_aeroporto, v_nome_cidade, v_nome_pais, v_sigla_pais
      FROM Aeroporto A
      JOIN Cidade C   ON (A.cidade_codigo = C.codigo)
      JOIN Pais   P   ON (C.pais_sigla    = P.sigla)
     WHERE A.sigla = UPPER(p_sigla);

    IF NOT FOUND THEN
        RAISE NOTICE 'Aeroporto com sigla "%" não encontrado.', p_sigla;
        RETURN NULL;
    END IF;

    v_resultado := v_nome_aeroporto || ' - ' || v_nome_cidade;

    IF v_sigla_pais <> 'BRA' THEN
        v_resultado := v_resultado || ' / ' || v_nome_pais;
    END IF;

    RETURN v_resultado;
END;
$$ LANGUAGE plpgsql;

-- EXERCÍCIO 3
-- Recebe dados de um piloto (nome, cpf, data nasc, sexo,
-- cidade_codigo, matrícula e código ANAC).
-- Tabelas: Pessoa, Funcionario e Piloto.
-- Se CPF já cadastrado => atualização.
-- Se CPF não cadastrado => novo cadastro.
-- Retorna o ID da pessoa relacionada ao piloto.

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
    SELECT id
    INTO v_pessoa_id
    FROM Pessoa
    WHERE cpf = p_cpf
    LIMIT 1;

    IF FOUND THEN
        RAISE NOTICE 'CPF % já cadastrado (ID: %). Atualizando dados...', p_cpf, v_pessoa_id;

        UPDATE Pessoa
        SET nome           = p_nome,
            data_nasc      = p_data_nasc,
            sexo           = p_sexo,
            cidade_codigo  = p_cidade_codigo
        WHERE id = v_pessoa_id;

        IF EXISTS (SELECT 1 FROM Funcionario WHERE pessoa_id = v_pessoa_id) THEN
            UPDATE Funcionario
            SET matricula = p_matricula
            WHERE pessoa_id = v_pessoa_id;
        ELSE
            INSERT INTO Funcionario (pessoa_id, matricula)
            VALUES (v_pessoa_id, p_matricula);
        END IF;

        IF EXISTS (SELECT 1 FROM Piloto WHERE pessoa_id = v_pessoa_id) THEN
            UPDATE Piloto
            SET codigo_anac = p_codigo_anac
            WHERE pessoa_id = v_pessoa_id;
        ELSE
            INSERT INTO Piloto (pessoa_id, codigo_anac)
            VALUES (v_pessoa_id, p_codigo_anac);
        END IF;

    ELSE
        RAISE NOTICE 'CPF % não encontrado. Realizando novo cadastro...', p_cpf;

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

-- EXERCÍCIO 4
-- Recebe o código de uma cidade e um período (duas datas).
-- Retorna a quantidade de voos cujo aeroporto de DESTINO
-- esteja naquela cidade, no período informado.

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
    IF p_data_inicio > p_data_fim THEN
        RAISE NOTICE 'Data de início (%) deve ser anterior à data final (%).', p_data_inicio, p_data_fim;
        RETURN NULL;
    END IF;

    SELECT COUNT(*)
      INTO v_quantidade
      FROM Voo V
      JOIN Aeroporto A ON (V.aeroporto_pouso = A.sigla)
     WHERE A.cidade_codigo = p_cidade_codigo
       AND V.data_hora_pouso BETWEEN p_data_inicio
                                 AND p_data_fim + interval '1 day' - interval '1 second';

    RETURN v_quantidade;
END;
$$ LANGUAGE plpgsql;

-- EXERCÍCIO 5
-- Utiliza a função Fn_Qtd_Voos_Destino_Cidade para obter
-- as 5 cidades que mais receberam voos
-- entre '2020-01-01' e '2025-12-31'.

SELECT
    C.codigo                                                        AS cidade_codigo,
    C.nome                                                          AS cidade,
    Fn_Qtd_Voos_Destino_Cidade(C.codigo, '2020-01-01', '2025-12-31') AS total_voos_recebidos
FROM Cidade C
ORDER BY total_voos_recebidos DESC
LIMIT 5;