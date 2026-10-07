CREATE OR REPLACE VIEW Vpessoa1 AS 

SELECT
    numero,
    primeiro_nome,
    inicial_nome_meio,
    sobrenome,
    primeiro_nome || ' ' || inicial_nome_meio || ' ' || sobrenome AS nome_completo,
    CAST(peso_quilos AS numeric(5,1)) AS massa_kg,
    (altura_centimetros::int/100.0)::numeric(3,2) AS altura_metros
FROM
    fake;

select nome_completo, massa_kg, altura_metros
from Vpessoa1
limit 5;

CREATE OR REPLACE VIEW Vpessoa2 AS
select
    *,
    (massa_kg/(altura_metros*altura_metros))::numeric(4,2) AS imc
FROM Vpessoa1;

select *from Vpessoa2 limit 10;

CREATE OR REPLACE VIEW Vpessoa3 AS
select *,
    case
        when imc < 18.5 then 'abaixo do peso'
        when imc < 25 then 'peso normal'
        when imc < 30 then 'excesso de peso'
        when imc < 35 then 'obesidade G1'
        when imc < 40 then 'obesidade G2'
        else 'obesidade G3'
    end as classificacao_imc
from vpessoa2;

select *from vpessoa3 
where classificacao_imc iLIKE 'obesidade G3%'
limit 10;


/*
    < 18.5          'abaixo do peso'
    [18.5, 25)      'peso normal'
    [25, 30)        'excesso de peso'
    [30, 35)        'obesidade G1'
    [35, 40)        'obesidade G2'
    >=40            'obesidade G3'
*/