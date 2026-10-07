/*
1) Criação das tabelas da simulação 
*/

DROP TABLE IF EXISTS resumoPessoas;
DROP TABLE IF EXISTS Pessoa;
DROP TABLE IF EXISTS Pessoa2;

CREATE TABLE resumoPessoas
(
    id serial not null primary key,
    sexo char(1) NOT NULL,
    nome varchar(20) NOT NULL,
    quantidade int NOT NULL
);

CREATE TABLE Pessoa
(
  id serial not null,
  pessoa_id int NOT NULL,
  ordem int NOT NULL,
  data_nasc date NULL
);

CREATE TABLE Pessoa2
(
  id serial not null,
  pessoa_id int NOT NULL,
  ordem int NOT NULL,
  data_nasc date NULL
);


/*

2) INSTRUÇÃO: Aqui você deve importar 
  os dados fornecedos no arquivo listaNomesBrasil.csv
OBS: 
	Formato: csv
	Codificação (Encofing): UTF8
	Colunas: Todas exceto ID
	Cabeçalho (Header): SIM
	Delimitador: ; 

*/

  
COPY resumoPessoas(sexo, nome, quantidade) FROM
  '/home/vinicius/FACUL/banco_de_dados/indicies/listaNomesBrasil.csv' csv -- observe o caminho para o arquivo
  header delimiter ';' quote '"';


/*
3) Algumas consultas exemplificando os dados a serem gerados
OBSERVAÇÕES: Faça a análise consulta por consulta.
*/

SELECT * FROM resumoPessoas;

SELECT sexo, nome, quantidade, 
  quantidade/1000.0 milhares,
  cast(quantidade/1000.0 as numeric(8,2)) quant_milhares,
  (quantidade/1000.0) :: numeric(8,2)
FROM resumoPessoas;

SELECT nome, 
  generate_series(1, quantidade/100000) S
FROM resumoPessoas;


SELECT nome, count(*)
FROM
(
	SELECT nome, 
       generate_series(1, quantidade/100000) S
    FROM resumoPessoas
)X
group by nome
order by 2 DESC;

SELECT nome, 
   generate_series(1, quantidade/100000) S
FROM resumoPessoas
ORDER BY random();

SELECT nome, 
  generate_series(1, quantidade/100000) S
FROM resumoPessoas
WHERE nome iLIKE 'R%'
ORDER BY random();

SELECT nome, generate_series(1, quantidade/100000) S
FROM resumoPessoas
WHERE nome iLIKE 'M%'
ORDER BY random();

EXPLAIN ANALYZE 
SELECT ID, sexo, 
   generate_series(1, quantidade/1000) S  
FROM resumoPessoas;

/*
para GERAR pouco mais de 5 milhões de registros
aqui dividimos a quantidade por 10
*/

EXPLAIN ANALYZE 
INSERT INTO Pessoa (pessoa_id, ordem)
SELECT * 
FROM (
    SELECT ID, generate_series(1, quantidade/10) S
    FROM resumoPessoas
    where NOT EXISTS (SELECT 1 FROM Pessoa)
    ORDER by random()
) X
ORDER BY random();
 
SELECT count(*)/10^6 FROM pessoa;

EXPLAIN ANALYZE 
select pessoa_id, max(ordem) 
from pessoa 
group by 1 
order by 2 desc;



/*
count versus MAX(id)
*/

EXPLAIN ANALYZE SELECT count(*) FROM Pessoa;

EXPLAIN ANALYZE SELECT MAX(id) FROM Pessoa;

ALTER TABLE Pessoa ADD CONSTRAINT PK_Pessoa_ID PRIMARY KEY(ID);

EXPLAIN ANALYZE SELECT count(*) FROM Pessoa;

EXPLAIN ANALYZE SELECT MAX(id) FROM Pessoa;


/*
Atualização das datas de nascimento: aleatórias
*/

SELECT current_date; -- data atual

SELECT setseed(0.5); -- valor entre -1.0 e 1.0

select (random()*1000)::INT;

SELECT current_date - random()*100000*interval '1 day';
SELECT current_date - random()*100000*interval '1 day';
SELECT current_date - random()*100000*interval '1 day';

EXPLAIN ANALYZE
UPDATE Pessoa SET data_nasc = 
    current_date - random()*100000*interval '1 day';

/*
Aqui faremos uma cópia de todos os dados da tabela pessoa
   para a tabela Pessoa2. 
*/

INSERT INTO Pessoa2
SELECT * FROM Pessoa
WHERE NOT EXISTS -- Garantir que será executado uma única vez
  (SELECT 1 FROM Pessoa2); 

/*
Criação dos índices na tabela Pessoa2.
*/

ALTER TABLE Pessoa2 ADD CONSTRAINT PK_Pessoa2_ID PRIMARY KEY(ID);

CREATE INDEX Indice_pessoa_id_pessoa 
   ON Pessoa2(pessoa_id);

CREATE INDEX Indice_pessoa_id_ID_pessoa 
   ON Pessoa2(pessoa_id, id);   

CREATE INDEX Indice_nascimento_pessoa 
   ON Pessoa2(data_nasc);


/*
Consultas e comparações de performance, com e sem índices.
*/

EXPLAIN ANALYZE
SELECT MAX(data_nasc) FROM pessoa;

EXPLAIN ANALYZE
SELECT min(data_nasc) FROM pessoa;

EXPLAIN ANALYZE
SELECT MAX(data_nasc) FROM Pessoa2;

EXPLAIN ANALYZE
SELECT min(data_nasc) FROM Pessoa2;

EXPLAIN ANALYZE
SELECT (SELECT MAX(data_nasc) FROM pessoa),
       (SELECT MIN(data_nasc) FROM pessoa),
       (SELECT MAX(data_nasc) FROM Pessoa2),
       (SELECT MIN(data_nasc) FROM Pessoa2)

EXPLAIN ANALYZE
SELECT count(*) FROM Pessoa
WHERE Data_Nasc  = '2025/01/05';

EXPLAIN ANALYZE
SELECT count(*) FROM Pessoa2
WHERE Data_Nasc = '2025/01/05';

SELECT * FROM Pessoa
WHERE Data_Nasc = '2025/01/05'; 



EXPLAIN ANALYZE
SELECT count(*) FROM Pessoa
WHERE Data_Nasc  = '2050/12/25';

EXPLAIN ANALYZE
SELECT count(*) FROM Pessoa2
WHERE Data_Nasc = '2050/12/25';

EXPLAIN ANALYZE
SELECT min(data_nasc)
FROM pessoa P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'pedro' or nome = 'Pedro';

EXPLAIN ANALYZE
SELECT min(data_nasc)
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'pedro' or nome = 'Pedro';

EXPLAIN ANALYZE
SELECT min(X.nascimento) 
FROM
(
	SELECT min(data_nasc) nascimento
	FROM Pessoa2 P JOIN resumoPessoas R
	  ON P.pessoa_id = R.id
	WHERE nome = 'pedro' 
	UNION
	SELECT min(data_nasc) nascimento
	FROM Pessoa2 P JOIN resumoPessoas R
	  ON P.pessoa_id = R.id
	WHERE nome = 'Pedro'
) X ;

SELECT min(data_nasc)
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'Pedro';

EXPLAIN ANALYZE
SELECT min(data_nasc)
FROM pessoa P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'Vanessa';

EXPLAIN ANALYZE
SELECT min(data_nasc)
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'Vanessa';

EXPLAIN ANALYZE
SELECT date_part('year', data_nasc), count(*)
FROM pessoa P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'Rafael'  
  and date_part('year', data_nasc) > 1950
GROUP by 1
ORDER by 2 desc;


EXPLAIN ANALYZE
SELECT date_part('year', data_nasc), count(*)
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'Rafael'  
  and date_part('year', data_nasc) > 1950
GROUP by 1
ORDER by 2 desc;


EXPLAIN ANALYZE
SELECT Nome, COUNT(*) 
FROM pessoa P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
GROUP BY Nome
ORDER by count(*) DESC;

EXPLAIN ANALYZE
SELECT Nome, COUNT(*) 
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
GROUP BY Nome
ORDER by count(*) DESC;

EXPLAIN ANALYZE
SELECT P.pessoa_id, COUNT(*) 
FROM pessoa P 
WHERE P.pessoa_id = 40
GROUP BY P.pessoa_id;


EXPLAIN ANALYZE
SELECT P.pessoa_id, COUNT(*) 
FROM Pessoa2 P 
WHERE P.pessoa_id = 40
GROUP BY P.pessoa_id;

SELECT data_nasc,
   date_part('day', data_nasc) dia,
   date_part('month', data_nasc) mes,
   date_part('year', data_nasc) ano   
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
LIMIT 5;

EXPLAIN-- ANALYZE
SELECT nome, count(*)
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE date_part('month', data_nasc) = 8 
  AND date_part('day', data_nasc) = 13
GROUP by nome
ORDER by 2 desc;


EXPLAIN ANALYZE
SELECT nome, count(*)
FROM pessoa P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE data_nasc IN 
(
    SELECT generate_series('1700/08/13', '2021/08/13', 
	interval '1 year')
)
GROUP by nome
ORDER by 2 desc;

EXPLAIN ANALYZE
SELECT nome, count(*)
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE data_nasc IN 
(
    SELECT generate_series('1700/08/13', '2021/08/13', 
	interval '1 year')
)
GROUP by nome
ORDER by 2 desc;

EXPLAIN ANALYZE
SELECT nome, count(*)
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE data_nasc IN 
(
    SELECT generate_series('1970/08/13', '2021/08/13', 
	interval '1 year')
)
GROUP by nome
ORDER by 2 desc;


EXPLAIN ANALYZE
SELECT nome, count(*)
FROM pessoa P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE data_nasc BETWEEN '2010/01/01' AND '2014/12/31'
GROUP by nome
ORDER by 2 desc;

EXPLAIN ANALYZE
SELECT nome, count(*)
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE data_nasc BETWEEN '2010/01/01' AND '2014/12/31'
GROUP by nome
ORDER by 2 desc;

SELECT * FROM ResumoPessoas;
SELECT * FROM ResumoPessoas where id = 19;

SELECT * FROM Pessoa limit 5;

EXPLAIN ANALYZE
SELECT  min(ordem), AVG(ordem), MAX(ordem)
FROM pessoa
WHERE pessoa_id = 19;

EXPLAIN ANALYZE
SELECT  min(ordem), AVG(ordem), MAX(ordem)
FROM Pessoa2
WHERE pessoa_id = 19; 

EXPLAIN ANALYZE 
SELECT  min(ordem), MAX(ordem)
FROM pessoa P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'Carlos'; 

EXPLAIN ANALYZE
SELECT  min(ordem), MAX(ordem)
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'Carlos'; --205.163

-- --SELECT (771.02/205.163) :: numeric(10,2); 

SELECT ordem, *
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'Carlos'
   and ordem between 1 and 200
order by ordem
limit 100;


DROP INDEX if exists Indice_pessoa_id_ordem_pessoa;

CREATE INDEX Indice_pessoa_id_ordem_pessoa 
   ON Pessoa2(pessoa_id, ordem);


EXPLAIN ANALYZE
SELECT  min(ordem), MAX(ordem)
FROM Pessoa2 P JOIN resumoPessoas R
  ON P.pessoa_id = R.id
WHERE nome = 'Carlos'; 

explain analyze
SELECT  min(ordem),  MAX(ordem)
FROM Pessoa2 
WHERE pessoa_id = 5; --'Carlos' 

explain (VERBOSE TRUE)
SELECT  min(ordem), MAX(ordem)
FROM Pessoa2
WHERE pessoa_id = (
   SELECT id from ResumoPessoas 
   WHERE nome = 'Carlos'
);

explain analyze
SELECT  min(ordem), MAX(ordem)
FROM Pessoa2
WHERE pessoa_id = (
   SELECT id from ResumoPessoas 
   WHERE nome = 'Carlos'
); 
