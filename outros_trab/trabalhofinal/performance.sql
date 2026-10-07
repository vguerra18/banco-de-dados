-- Etapa opcional: replica cada transacao 5 vezes.
SELECT * FROM fn_simula_performance();

EXPLAIN ANALYZE
SELECT city, payment_method, count(*) AS total_fraudes
FROM vw_transacoes_bancarias
WHERE is_fraud = 1
GROUP BY city, payment_method
ORDER BY total_fraudes DESC
LIMIT 10;
