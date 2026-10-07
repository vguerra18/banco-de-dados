CREATE OR REPLACE FUNCTION Listar_cpfs()
RETURNS INT
AS $$
DECLARE
    _id INT ;
    _cpf varchar(14);
    quant int;

    cursor_p CURSOR FOR
        SELECT id, CPF
        FROM pessoa
        ORDER BY id
        LIMIT 20;
BEGIN
    quant := 0;

    OPEN cursor_p;
    FETCH LAST FROM cursor_p INTO _id, _cpf;

    LOOP
        FETCH RELATIVE -2 FROM cursor_p INTO _id, _cpf;
        EXIT WHEN NOT FOUND;

        RAISE NOTICE '% - %', _id, _cpf;
        quant := quant + 1;
    END LOOP;    

    CLOSE cursor_p;
    RETURN quant;
END;
$$ LANGUAGE plpgsql;