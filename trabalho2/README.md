# Compras em shopping

Projeto de importação e normalização do Customer Shopping Dataset. Consulte o [README principal](../README.md) para criar o banco e executar o script com um caminho configurável para o CSV.

| Arquivo | Finalidade |
| --- | --- |
| `script.sql` | Define funções, importa o CSV, cria sete tabelas normalizadas e a view |
| `performance.sql` | Executa a simulação opcional de pelo menos 5 milhões de registros e o `EXPLAIN ANALYZE` |
| `consultas.sql` | Conferências da carga, integridade, criptografia, modelagem e resultados de desempenho |
| `customer_shopping_data.csv` | Base original de 99.457 compras |
| `pgmod.dbm` | Modelo pgModeler da versão original |
| `modelo_fisico.png` | Imagem do modelo físico |

A função `fn_importar_normalizar_compras(20, '/caminho/no/servidor/arquivo.csv')` também aceita o caminho diretamente. Sua execução recria as tabelas deste trabalho. A simulação ficou separada para permitir explorar a carga antes de gerar milhões de linhas.

O [resumo da modelagem](../outros_trab/resumo_modelagem.md) detalha tabelas, relacionamentos e a view. As [limitações técnicas](../docs/avaliacao.md) explicam as hipóteses de normalização e criptografia.

