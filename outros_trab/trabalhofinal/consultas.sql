/* 1 - Conferencia da carga de dados */

SELECT 'transacao_bruta' AS tabela, count(*) AS total
FROM transacao_bruta
UNION ALL
SELECT 'transacao_bancaria', count(*)
FROM transacao_bancaria
UNION ALL
SELECT 'vw_transacoes_bancarias', count(*)
FROM vw_transacoes_bancarias;


/* 2 - Conferencia da normalizacao de clientes */

SELECT
    count(*) AS linhas_na_bruta,
    count(DISTINCT customer_id) AS clientes_distintos
FROM transacao_bruta;

SELECT count(*) AS clientes_normalizados
FROM cliente;


/* 3 - Conferencia das tabelas de dominio */

SELECT 'pais' AS tabela, count(*) AS total
FROM pais
UNION ALL
SELECT 'cidade', count(*)
FROM cidade
UNION ALL
SELECT 'categoria_comerciante', count(*)
FROM categoria_comerciante
UNION ALL
SELECT 'metodo_pagamento', count(*)
FROM metodo_pagamento
UNION ALL
SELECT 'tipo_dispositivo', count(*)
FROM tipo_dispositivo
UNION ALL
SELECT 'tipo_fraude', count(*)
FROM tipo_fraude;


/* 4 - Exemplo da tabela normalizada com chaves estrangeiras */

SELECT
    transaction_id,
    cliente_id,
    cidade_id,
    categoria_id,
    metodo_pagamento_id,
    tipo_dispositivo_id,
    tipo_fraude_id
FROM transacao_bancaria
LIMIT 10;


/* 5 - Exemplo da view denormalizada */

SELECT
    transaction_id,
    customer_id,
    country,
    city,
    merchant_category,
    payment_method,
    device_type,
    transaction_amount,
    is_fraud,
    fraud_type
FROM vw_transacoes_bancarias
LIMIT 10;


/* 6 - Prova de que os dados sensiveis estao criptografados na tabela cliente */

SELECT
    left(encode(customer_id_crip, 'hex'), 32) || '...' AS customer_id_crip,
    left(encode(credit_score_crip, 'hex'), 32) || '...' AS credit_score_crip,
    left(encode(account_balance_crip, 'hex'), 32) || '...' AS account_balance_crip
FROM cliente
LIMIT 5;


/* 7 - Prova de descriptografia pela view */

SELECT
    customer_id,
    credit_score,
    account_balance,
    transaction_freq_monthly
FROM vw_transacoes_bancarias
LIMIT 5;


/* 8 - Conferencia de integridade dos relacionamentos */

SELECT count(*) AS transacoes_sem_cliente
FROM transacao_bancaria T
LEFT JOIN cliente C ON (T.cliente_id = C.id)
WHERE C.id IS NULL;

SELECT count(*) AS transacoes_sem_cidade
FROM transacao_bancaria T
LEFT JOIN cidade CI ON (T.cidade_id = CI.id)
WHERE CI.id IS NULL;


/* 9 - Tipos de fraude reais */

SELECT
    fraud_type,
    count(*) AS total
FROM vw_transacoes_bancarias
WHERE is_fraud = 1
GROUP BY fraud_type
ORDER BY total DESC;


/* 10 - Percentual de fraude por categoria comercial */

SELECT
    merchant_category,
    count(*) AS total_transacoes,
    sum(is_fraud) AS total_fraudes,
    round((sum(is_fraud)::numeric / count(*)) * 100, 2) AS percentual_fraude
FROM vw_transacoes_bancarias
GROUP BY merchant_category
ORDER BY percentual_fraude DESC;


/* 11 - Conferencia da tabela criada na simulacao */

SELECT to_regclass('simulacao_performance') IS NOT NULL AS tem_performance \gset
\if :tem_performance
SELECT count(*) AS registros_simulacao
FROM simulacao_performance;

\else
\echo 'Simulacao ainda nao executada. Consulte performance.sql.'
\endif
