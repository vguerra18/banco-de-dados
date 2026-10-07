/*
Consultas de verificacao da modelagem e normalizacao - Trabalho Final BD2
*/

\echo '1) Quantidade de registros na tabela bruta, itens e view'

SELECT 'Compras_Bruto' AS objeto, count(*) AS registros FROM Compras_Bruto
UNION ALL
SELECT 'Item_Venda', count(*) FROM Item_Venda
UNION ALL
SELECT 'VCompras_Normalizadas', count(*) FROM VCompras_Normalizadas
ORDER BY objeto;

\echo '2) Quantidade de registros por tabela normalizada'

SELECT 'Genero_Cliente' AS tabela, count(*) AS registros FROM Genero_Cliente
UNION ALL
SELECT 'Shopping', count(*) FROM Shopping
UNION ALL
SELECT 'Forma_Pagamento', count(*) FROM Forma_Pagamento
UNION ALL
SELECT 'Categoria_Produto', count(*) FROM Categoria_Produto
UNION ALL
SELECT 'Cliente', count(*) FROM Cliente
UNION ALL
SELECT 'Nota_Fiscal', count(*) FROM Nota_Fiscal
UNION ALL
SELECT 'Item_Venda', count(*) FROM Item_Venda
ORDER BY tabela;

\echo '3) Comparacao entre valores distintos do CSV e tabelas normalizadas'

SELECT 'generos' AS verificacao,
       count(DISTINCT gender) AS distintos_no_csv,
       (SELECT count(*) FROM Genero_Cliente) AS registros_normalizados
FROM Compras_Bruto
UNION ALL
SELECT 'shoppings',
       count(DISTINCT shopping_mall),
       (SELECT count(*) FROM Shopping)
FROM Compras_Bruto
UNION ALL
SELECT 'formas_pagamento',
       count(DISTINCT payment_method),
       (SELECT count(*) FROM Forma_Pagamento)
FROM Compras_Bruto
UNION ALL
SELECT 'categorias',
       count(DISTINCT category),
       (SELECT count(*) FROM Categoria_Produto)
FROM Compras_Bruto
UNION ALL
SELECT 'clientes',
       count(DISTINCT customer_id),
       (SELECT count(*) FROM Cliente)
FROM Compras_Bruto
UNION ALL
SELECT 'notas_fiscais',
       count(DISTINCT invoice_no),
       (SELECT count(*) FROM Nota_Fiscal)
FROM Compras_Bruto;

\echo '4) Chaves primarias, estrangeiras e restricoes UNIQUE/CHECK'

SELECT tc.table_name,
       tc.constraint_name,
       tc.constraint_type
FROM information_schema.table_constraints tc
WHERE tc.table_schema = 'public'
  AND tc.table_name IN (
      'genero_cliente',
      'shopping',
      'forma_pagamento',
      'categoria_produto',
      'cliente',
      'nota_fiscal',
      'item_venda'
  )
ORDER BY tc.table_name, tc.constraint_type, tc.constraint_name;

\echo '5) Colunas por tabela: ajuda a verificar se nao ha atributos repetidos desnecessarios'

SELECT table_name,
       ordinal_position,
       column_name,
       data_type,
       is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN (
      'genero_cliente',
      'shopping',
      'forma_pagamento',
      'categoria_produto',
      'cliente',
      'nota_fiscal',
      'item_venda'
  )
ORDER BY table_name, ordinal_position;

\echo '6) Verificacao de duplicidade nas chaves naturais guardadas por hash'

SELECT 'Genero_Cliente.descricao_hash' AS campo, count(*) AS grupos_duplicados
FROM (
    SELECT descricao_hash
    FROM Genero_Cliente
    GROUP BY descricao_hash
    HAVING count(*) > 1
) X
UNION ALL
SELECT 'Shopping.nome_hash', count(*)
FROM (
    SELECT nome_hash
    FROM Shopping
    GROUP BY nome_hash
    HAVING count(*) > 1
) X
UNION ALL
SELECT 'Forma_Pagamento.descricao_hash', count(*)
FROM (
    SELECT descricao_hash
    FROM Forma_Pagamento
    GROUP BY descricao_hash
    HAVING count(*) > 1
) X
UNION ALL
SELECT 'Categoria_Produto.nome_hash', count(*)
FROM (
    SELECT nome_hash
    FROM Categoria_Produto
    GROUP BY nome_hash
    HAVING count(*) > 1
) X
UNION ALL
SELECT 'Cliente.codigo_cliente_hash', count(*)
FROM (
    SELECT codigo_cliente_hash
    FROM Cliente
    GROUP BY codigo_cliente_hash
    HAVING count(*) > 1
) X
UNION ALL
SELECT 'Nota_Fiscal.numero_nota_hash', count(*)
FROM (
    SELECT numero_nota_hash
    FROM Nota_Fiscal
    GROUP BY numero_nota_hash
    HAVING count(*) > 1
) X;

\echo '7) Verificacao de pares repetidos em Item_Venda'

SELECT count(*) AS pares_nota_categoria_duplicados
FROM (
    SELECT id_nota, id_categoria
    FROM Item_Venda
    GROUP BY id_nota, id_categoria
    HAVING count(*) > 1
) X;

\echo '8) Verificacao de chaves estrangeiras sem registro pai'

SELECT 'Cliente -> Genero_Cliente' AS relacionamento, count(*) AS registros_orfaos
FROM Cliente C
LEFT JOIN Genero_Cliente G ON G.id_genero = C.id_genero
WHERE G.id_genero IS NULL
UNION ALL
SELECT 'Nota_Fiscal -> Cliente', count(*)
FROM Nota_Fiscal N
LEFT JOIN Cliente C ON C.id_cliente = N.id_cliente
WHERE C.id_cliente IS NULL
UNION ALL
SELECT 'Nota_Fiscal -> Shopping', count(*)
FROM Nota_Fiscal N
LEFT JOIN Shopping S ON S.id_shopping = N.id_shopping
WHERE S.id_shopping IS NULL
UNION ALL
SELECT 'Nota_Fiscal -> Forma_Pagamento', count(*)
FROM Nota_Fiscal N
LEFT JOIN Forma_Pagamento F ON F.id_forma_pagamento = N.id_forma_pagamento
WHERE F.id_forma_pagamento IS NULL
UNION ALL
SELECT 'Item_Venda -> Nota_Fiscal', count(*)
FROM Item_Venda I
LEFT JOIN Nota_Fiscal N ON N.id_nota = I.id_nota
WHERE N.id_nota IS NULL
UNION ALL
SELECT 'Item_Venda -> Categoria_Produto', count(*)
FROM Item_Venda I
LEFT JOIN Categoria_Produto C ON C.id_categoria = I.id_categoria
WHERE C.id_categoria IS NULL;

\echo '9) Dependencias funcionais esperadas no CSV antes da normalizacao'
\echo '   Esperado: todas as colunas *_diferentes devem ter valor 1.'

SELECT 'customer_id -> gender, age' AS dependencia,
       max(qtd_generos) AS max_generos_diferentes,
       max(qtd_idades) AS max_idades_diferentes
FROM (
    SELECT customer_id,
           count(DISTINCT gender) AS qtd_generos,
           count(DISTINCT age) AS qtd_idades
    FROM Compras_Bruto
    GROUP BY customer_id
) X
UNION ALL
SELECT 'invoice_no -> customer_id, data, shopping, forma_pagamento',
       max(qtd_clientes),
       greatest(max(qtd_datas), max(qtd_shoppings), max(qtd_pagamentos))
FROM (
    SELECT invoice_no,
           count(DISTINCT customer_id) AS qtd_clientes,
           count(DISTINCT invoice_date) AS qtd_datas,
           count(DISTINCT shopping_mall) AS qtd_shoppings,
           count(DISTINCT payment_method) AS qtd_pagamentos
    FROM Compras_Bruto
    GROUP BY invoice_no
) X
UNION ALL
SELECT 'category -> preco_unitario',
       max(qtd_precos),
       1
FROM (
    SELECT category,
           count(DISTINCT round(price::numeric / quantity::numeric, 2)) AS qtd_precos
    FROM Compras_Bruto
    GROUP BY category
) X;

\echo '10) Categorias e precos unitarios usados na tabela Categoria_Produto'

SELECT pgp_sym_decrypt(nome_criptografado, 'chave_bd2') AS categoria,
       preco_unitario
FROM Categoria_Produto
ORDER BY categoria;

\echo '11) Consistencia do preco unitario: tabela normalizada x CSV'
\echo '    Esperado: diferenca = 0 para todas as categorias.'

SELECT B.category AS categoria_csv,
       round(max(B.price::numeric / B.quantity::numeric), 2) AS preco_calculado_csv,
       C.preco_unitario AS preco_normalizado,
       C.preco_unitario - round(max(B.price::numeric / B.quantity::numeric), 2) AS diferenca
FROM Compras_Bruto B
JOIN Categoria_Produto C
  ON C.nome_hash = encode(digest(B.category, 'sha256'), 'hex')
GROUP BY B.category, C.preco_unitario
ORDER BY B.category;

\echo '12) Comparacao linha a linha entre CSV tratado e view denormalizada'
\echo '    Esperado: faltando_na_view = 0 e sobrando_na_view = 0.'

WITH bruto_tratado AS (
    SELECT invoice_no::text AS numero_nota,
           to_date(invoice_date, 'DD/MM/YYYY') AS data_venda,
           customer_id::text AS codigo_cliente,
           gender::text AS genero,
           age::int AS idade,
           shopping_mall::text AS shopping,
           payment_method::text AS forma_pagamento,
           category::text AS categoria,
           quantity::int AS quantidade,
           round(price::numeric / quantity::numeric, 2)::numeric(10,2) AS preco_unitario,
           price::numeric(12,2) AS valor_total
    FROM Compras_Bruto
),
view_tratada AS (
    SELECT numero_nota,
           data_venda,
           codigo_cliente,
           genero,
           idade,
           shopping,
           forma_pagamento,
           categoria,
           quantidade,
           preco_unitario,
           valor_total
    FROM VCompras_Normalizadas
)
SELECT 'faltando_na_view' AS verificacao, count(*) AS registros
FROM (
    SELECT * FROM bruto_tratado
    EXCEPT ALL
    SELECT * FROM view_tratada
) X
UNION ALL
SELECT 'sobrando_na_view', count(*)
FROM (
    SELECT * FROM view_tratada
    EXCEPT ALL
    SELECT * FROM bruto_tratado
) X;

\echo '13) Comparacao de totais por categoria entre CSV e view'
\echo '    Esperado: valores iguais nas colunas total_csv e total_view.'

WITH total_csv AS (
    SELECT category AS categoria,
           sum(price::numeric)::numeric(14,2) AS total_csv
    FROM Compras_Bruto
    GROUP BY category
),
total_view AS (
    SELECT categoria,
           sum(valor_total)::numeric(14,2) AS total_view
    FROM VCompras_Normalizadas
    GROUP BY categoria
)
SELECT C.categoria,
       C.total_csv,
       V.total_view,
       (V.total_view - C.total_csv)::numeric(14,2) AS diferenca
FROM total_csv C
JOIN total_view V ON V.categoria = C.categoria
ORDER BY C.categoria;

\echo '14) Amostra da view denormalizada e descriptografada'

SELECT *
FROM VCompras_Normalizadas
ORDER BY data_venda, numero_nota
LIMIT 20;

\echo '15) Amostra dos dados criptografados e descriptografados'
\echo '    Mostra que os campos armazenados nas tabelas estao em bytea e sao recuperados pela chave.'

SELECT 'Cliente' AS tabela,
       codigo_cliente_criptografado AS valor_armazenado,
       pgp_sym_decrypt(codigo_cliente_criptografado, 'chave_bd2') AS valor_descriptografado
FROM Cliente
LIMIT 5;

SELECT 'Shopping' AS tabela,
       nome_criptografado AS valor_armazenado,
       pgp_sym_decrypt(nome_criptografado, 'chave_bd2') AS valor_descriptografado
FROM Shopping
LIMIT 5;

\echo '16) Consulta para explicar a 3FN na apresentacao'
\echo '    Cada atributo nao-chave deve depender da chave da propria tabela.'

SELECT 'Cliente' AS tabela,
       'id_cliente' AS chave_primaria,
       'codigo_cliente, idade e genero pertencem ao cliente' AS justificativa_3fn
UNION ALL
SELECT 'Nota_Fiscal',
       'id_nota',
       'data, cliente, shopping e forma de pagamento pertencem a nota'
UNION ALL
SELECT 'Item_Venda',
       'id_item',
       'quantidade depende do item; categoria e nota ficam por FK'
UNION ALL
SELECT 'Categoria_Produto',
       'id_categoria',
       'nome e preco unitario pertencem a categoria'
UNION ALL
SELECT 'Shopping',
       'id_shopping',
       'nome do shopping fica em uma tabela propria'
UNION ALL
SELECT 'Forma_Pagamento',
       'id_forma_pagamento',
       'descricao da forma de pagamento fica em uma tabela propria'
UNION ALL
SELECT 'Genero_Cliente',
       'id_genero',
       'descricao do genero fica em uma tabela propria';

\echo '17) Indices criados para apoio aos relacionamentos e busca'

SELECT schemaname,
       tablename,
       indexname,
       indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename IN (
      'cliente',
      'nota_fiscal',
      'item_venda',
      'categoria_produto',
      'shopping',
      'forma_pagamento',
      'genero_cliente',
      'simulacao_compras'
  )
ORDER BY tablename, indexname;

\echo '18) Resultado da simulacao de performance, se fn_simular_performance_compras ja foi executada'

SELECT to_regclass('resultado_performance_compras') IS NOT NULL AS tem_performance \gset
\if :tem_performance
SELECT etapa,
       operacao,
       quantidade_registros,
       repeticoes_base,
       tempo_ms,
       observacao
FROM Resultado_Performance_Compras
ORDER BY CASE operacao WHEN 'INSERCAO' THEN 1 WHEN 'BUSCA' THEN 2 ELSE 3 END,
         CASE etapa WHEN 'SEM_INDICES' THEN 1 WHEN 'COM_INDICES' THEN 2 ELSE 3 END;

\else
\echo 'Simulacao ainda nao executada. Consulte performance.sql.'
\endif
