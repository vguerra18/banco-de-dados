CREATE OR REPLACE FUNCTION fn_quant_moradores(p_nome varchar(30))
RETURNS TABLE 
(
    quant INT
)
AS $$
BEGIN
    RETURN QUERY
    SELECT COUNT(*)::INT
    FROM Cidade C 
    JOIN Pessoa P ON C.codigo = P.cidade_codigo
    WHERE C.nome_cidade = p_nome;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION listar_pares_cpfs()
RETURNS INT
AS $$
DECLARE
    _id1 INT;
    _cpf1 VARCHAR(14);

    _id2 INT;
    _cpf2 VARCHAR(14);

    quant INT;

    cursor_p CURSOR FOR
        SELECT id, cpf
        FROM pessoa
        ORDER BY id
        LIMIT 20;
BEGIN
    quant := 0;

    OPEN cursor_p;

    FETCH NEXT FROM cursor_p INTO _id1, _cpf1;

    LOOP
        FETCH NEXT FROM cursor_p INTO _id2, _cpf2;
        EXIT WHEN NOT FOUND;

        RAISE NOTICE '% - %  ||  % - %', _id1, _cpf1, _id2, _cpf2;

        quant := quant + 1;

        MOVE RELATIVE -1 FROM cursor_p;

        FETCH NEXT FROM cursor_p INTO _id1, _cpf1;
    END LOOP;

    CLOSE cursor_p;

    RETURN quant;
END;
$$ LANGUAGE plpgsql;