-- Etapa opcional: gera pelo menos 5 milhoes de linhas.
SELECT *
FROM fn_simular_performance_compras();

EXPLAIN ANALYZE
SELECT id_shopping, id_categoria, id_forma_pagamento, sum(valor_total) AS total_vendido
FROM Simulacao_Compras
WHERE data_venda BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
  AND id_categoria = (
      SELECT id_categoria
      FROM Categoria_Produto
      WHERE nome_hash = encode(digest('Clothing', 'sha256'), 'hex')
  )
  AND id_shopping = (
      SELECT id_shopping
      FROM Shopping
      WHERE nome_hash = encode(digest('Kanyon', 'sha256'), 'hex')
  )
  AND id_forma_pagamento = (
      SELECT id_forma_pagamento
      FROM Forma_Pagamento
      WHERE descricao_hash = encode(digest('Credit Card', 'sha256'), 'hex')
  )
  AND valor_total >= 1000
GROUP BY id_shopping, id_categoria, id_forma_pagamento;
