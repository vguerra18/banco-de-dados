INSERT INTO aeronave VALUES
 ('B', '737 MAX'),
 ('A', 'A330'),
 ('E', 'E-190');

INSERT INTO voo VALUES
    (1, 1, '2025-01-05 17:30', '2025-01-05 21:30', 'B', 'GRU', 'BPS', 31, 57),
    (2, 2, '2025-02-06 06:00', '2025-01-05 21:30', 'B', 'BPS', 'GRU', 31, 100),
    (5, 5, '2025-02-10 22:00', '2025-02-11 02:00', 'A', 'FLN', 'BPS', 100, 133);

SELECT numero_voo,
   data_hora_decolagem,
   data_hora_pouso,
   data_hora_pouso - data_hora_decolagem AS duracao_voo,
   voo.aeronave,
   Tipo.nome AS tipo_Aeronave,
   quant_assentos,
   Origem.sigla aeroporto_so,
   Origem.nome aeroporto_origem,
   Cidade_O.nome_cidade Cidade_origem,
   Destino.sigla aeroporto_sd,
   Destino.nome aeroporto_destino,   
   Cidade_D.nome_cidade Cidade_destino,
   piloto.codigo_anac AS piloto_codigo_anac,
   piloto.nome AS piloto

FROM voo JOIN Aeronave ON (voo.Aeronave = Aeronave.codigo)
   JOIN Tipo_Aeronave Tipo ON (Tipo_sigla = Tipo.sigla)
   JOIN Aeroporto Origem ON (aeroporto_decolagem = origem.sigla)
   JOIN Aeroporto Destino ON (aeroporto_pouso = destino.sigla)
   JOIN Cidade Cidade_O ON (Cidade_O.codigo = Origem.cidade_id)
   JOIN Cidade Cidade_D ON (Cidade_D.codigo = Destino.cidade_id)
   JOIN Piloto ON (voo.piloto_id = piloto.pessoa_id)
   JOIN Pessoa Pessoa_P ON (piloto.pessoa_id = Pessoa_P.id)
   JOIN Piloto CoPiloto ON (voo.coopiloto_id = coopiloto.pessoa_P)
   JOIN 

/*
aeroporto de decolagem:
    sigla,
    nome do aeroporto,
    cidade do aeroporto
aeroporto de pouso:
    sigla,
    nome do aeroporto,
    cidade do aeroporto
piloto:
    ID,
    nome,
    codigo_anac
co-piloto:
    ID,
    nome,
    codigo_anac
*/
