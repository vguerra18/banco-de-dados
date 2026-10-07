-- 1- Tabela de progressão de carreira
DROP TABLE IF EXISTS config_progressao_carreira CASCADE;
CREATE TABLE config_progressao_carreira (
    anos_limite INTEGER       NOT NULL,
    percentual  NUMERIC(5,2)  NOT NULL,
    bonus_fixo  NUMERIC(10,2) NOT NULL
);

-- 1.a) Popular a tabela de progressão
CREATE OR REPLACE FUNCTION fn_popular_progressao_carreira()
RETURNS VOID LANGUAGE plpgsql AS $$
BEGIN
    DELETE FROM config_progressao_carreira;
    INSERT INTO config_progressao_carreira VALUES
        (  5,  6.00,    0.00),
        ( 15, 24.00,    0.00),
        ( 25, 50.00,    0.00),
        (100, 55.00, 7000.00);
END;
$$;

-- 1.b) Exibir a tabela de progressão com cursores
CREATE OR REPLACE FUNCTION fn_exibir_progressao_carreira()
RETURNS VOID LANGUAGE plpgsql AS $$
DECLARE
    cur CURSOR FOR
        SELECT anos_limite, percentual, bonus_fixo
        FROM config_progressao_carreira ORDER BY anos_limite;
    rec           RECORD;
    anos_anterior INTEGER := 0;
    desc_faixa    TEXT;
BEGIN
    RAISE NOTICE '%-30s | %-14s | %s', 'Faixa (anos)', 'Acréscimo (%)', 'Bônus ($)';
    OPEN cur;
    LOOP
        FETCH cur INTO rec;
        EXIT WHEN NOT FOUND;
        IF anos_anterior = 0 THEN
            desc_faixa := 'De 0 até ' || rec.anos_limite || ' anos';
        ELSIF rec.anos_limite = 100 THEN
            desc_faixa := 'Acima de ' || anos_anterior || ' anos';
        ELSE
            desc_faixa := 'De ' || (anos_anterior + 1) || ' até ' || rec.anos_limite || ' anos';
        END IF;
        RAISE NOTICE '%-30s | %-14s | %s',
            desc_faixa,
            rec.percentual || '%',
            CASE WHEN rec.bonus_fixo = 0 THEN 'Sem bônus' ELSE '$ ' || rec.bonus_fixo END;
        anos_anterior := rec.anos_limite;
    END LOOP;
    CLOSE cur;
END;
$$;

-- ITEM 2 — Tabela de níveis ANAC
DROP TABLE IF EXISTS config_niveis_anac CASCADE;
CREATE TABLE config_niveis_anac (
    nivel      INTEGER       NOT NULL,
    faixa_ini  INTEGER       NOT NULL,
    faixa_fim  INTEGER       NOT NULL,  
    bonus_fixo NUMERIC(10,2) NOT NULL
);

-- 2.a) Popular a tabela de níveis ANAC
CREATE OR REPLACE FUNCTION fn_popular_niveis_anac()
RETURNS VOID LANGUAGE plpgsql AS $$
BEGIN
    DELETE FROM config_niveis_anac;
    INSERT INTO config_niveis_anac VALUES
        (1,       0,  900000,    0.00),
        (2,  900001, 1150000,  700.00),
        (3, 1150001, 1350000, 1875.00),
        (4, 1350001,       0, 3200.00);
END;
$$;

-- 2.b) Exibir a tabela de níveis ANAC com cursores
CREATE OR REPLACE FUNCTION fn_exibir_niveis_anac()
RETURNS VOID LANGUAGE plpgsql AS $$
DECLARE
    cur CURSOR FOR
        SELECT nivel, faixa_ini, faixa_fim, bonus_fixo
        FROM config_niveis_anac ORDER BY nivel;
    rec RECORD;
BEGIN
    RAISE NOTICE '%-6s | %-30s | %s', 'Nível', 'Faixa ANAC', 'Bônus ($)';
    OPEN cur;
    LOOP
        FETCH cur INTO rec;
        EXIT WHEN NOT FOUND;
        RAISE NOTICE '%-6s | %-30s | %s',
            rec.nivel,
            CASE WHEN rec.faixa_ini = 0   THEN 'Até '         || rec.faixa_fim
                 WHEN rec.faixa_fim = 0   THEN 'A partir de ' || rec.faixa_ini
                 ELSE rec.faixa_ini || ' a ' || rec.faixa_fim END,
            CASE WHEN rec.bonus_fixo = 0 THEN 'Sem bônus' ELSE '$ ' || rec.bonus_fixo END;
    END LOOP;
    CLOSE cur;
END;
$$;

-- ITEM 3 — Atualização de salários de pilotos com cursores
-- total_acrescimos = acréscimo percentual sobre o salário base
-- total_bonus      = bônus de carreira + bônus ANAC
CREATE OR REPLACE FUNCTION fn_atualizar_salarios_pilotos(p_salario_base NUMERIC)
RETURNS TABLE (
    id_piloto        INTEGER,
    nome             VARCHAR(60),
    cpf              VARCHAR(14),
    data_nasc        DATE,
    idade_anos       INTEGER,
    cidade           VARCHAR(50),
    sexo_desc        TEXT,
    matricula        INTEGER,
    cod_anac         NUMERIC(9),
    nivel_anac       INTEGER,
    salario_base     NUMERIC,
    total_acrescimos NUMERIC,
    total_bonus      NUMERIC,
    salario_final    NUMERIC
) LANGUAGE plpgsql AS $$
DECLARE
    cur_pilotos CURSOR FOR
        SELECT p.id, p.nome, p.cpf, p.data_nasc, p.sexo,
               c.nome_cidade, f.matricula, pl.codigo_anac
        FROM   Piloto pl
        JOIN   Funcionario f ON f.pessoa_id  = pl.pessoa_id
        JOIN   Pessoa      p ON p.id         = pl.pessoa_id
        JOIN   Cidade      c ON c.codigo     = p.cidade_codigo
        ORDER BY p.id;

    cur_progressao CURSOR FOR
        SELECT anos_limite, percentual, bonus_fixo
        FROM config_progressao_carreira ORDER BY anos_limite;

    cur_anac CURSOR FOR
        SELECT nivel, faixa_ini, faixa_fim, bonus_fixo
        FROM config_niveis_anac ORDER BY nivel;

    v_piloto         RECORD;
    v_prog           RECORD;
    v_anac_rec       RECORD;
    v_anos_carreira  INTEGER;
    v_percentual     NUMERIC;
    v_bonus_carreira NUMERIC;
    v_bonus_anac     NUMERIC;
    v_nivel_anac     INTEGER;
BEGIN
    OPEN cur_pilotos;
    LOOP
        FETCH cur_pilotos INTO v_piloto;
        EXIT WHEN NOT FOUND;

        v_anos_carreira  := GREATEST(DATE_PART('year', AGE(CURRENT_DATE, v_piloto.data_nasc))::INTEGER - 23, 0);
        v_percentual     := 0;
        v_bonus_carreira := 0;
        v_bonus_anac     := 0;
        v_nivel_anac     := 0;

        OPEN cur_progressao;
        LOOP
            FETCH cur_progressao INTO v_prog;
            EXIT WHEN NOT FOUND;
            IF v_anos_carreira <= v_prog.anos_limite THEN
                v_percentual     := v_prog.percentual;
                v_bonus_carreira := v_prog.bonus_fixo;
                EXIT;
            END IF;
        END LOOP;
        CLOSE cur_progressao;

        OPEN cur_anac;
        LOOP
            FETCH cur_anac INTO v_anac_rec;
            EXIT WHEN NOT FOUND;
            IF (v_anac_rec.faixa_fim = 0 AND v_piloto.codigo_anac >= v_anac_rec.faixa_ini)
            OR (v_anac_rec.faixa_fim <> 0 AND v_piloto.codigo_anac BETWEEN v_anac_rec.faixa_ini AND v_anac_rec.faixa_fim) THEN
                v_nivel_anac := v_anac_rec.nivel;
                v_bonus_anac := v_anac_rec.bonus_fixo;
                EXIT;
            END IF;
        END LOOP;
        CLOSE cur_anac;

        total_acrescimos := ROUND(p_salario_base * v_percentual / 100.0, 2);
        total_bonus      := v_bonus_carreira + v_bonus_anac;
        salario_final    := p_salario_base + total_acrescimos + total_bonus;

        UPDATE Funcionario SET salario = salario_final WHERE pessoa_id = v_piloto.id;

        id_piloto  := v_piloto.id;
        nome       := v_piloto.nome;
        cpf        := v_piloto.cpf;
        data_nasc  := v_piloto.data_nasc;
        idade_anos := DATE_PART('year', AGE(CURRENT_DATE, v_piloto.data_nasc))::INTEGER;
        cidade     := v_piloto.nome_cidade;
        sexo_desc  := CASE v_piloto.sexo WHEN 'M' THEN 'Masculino' ELSE 'Feminino' END;
        matricula  := v_piloto.matricula;
        cod_anac   := v_piloto.codigo_anac;
        nivel_anac := v_nivel_anac;
        salario_base := p_salario_base;
        RETURN NEXT;
    END LOOP;
    CLOSE cur_pilotos;
END;
$$;

-- TESTES
SELECT fn_popular_progressao_carreira();
SELECT fn_exibir_progressao_carreira();
SELECT fn_popular_niveis_anac();
SELECT fn_exibir_niveis_anac();

-- 3.a) Chamadas de teste
SELECT * FROM fn_atualizar_salarios_pilotos(8000.00);
SELECT * FROM fn_atualizar_salarios_pilotos(12000.00);