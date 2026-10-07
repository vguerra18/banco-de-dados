# Transações bancárias e fraude

Projeto SQL para normalização de uma base de transações e consulta de registros classificados como fraude. A implementação não treina um modelo de detecção: utiliza a classificação fornecida pelo dataset.

| Arquivo | Finalidade |
| --- | --- |
| `script.sql` | Importação, tabelas, constraints, criptografia e view |
| `performance.sql` | Simulação opcional com cinco réplicas de cada transação |
| `consultas.sql` | Conferências da carga, relacionamentos e consultas de fraude |
| `bank_fraud_sample.csv` | Primeiros 1.000 registros do CSV local, para uma execução menor |
| `mod.dbm` | Modelo pgModeler da versão original |
| `modelo_render.png` | Imagem do modelo físico |

O CSV completo tem 1 milhão de registros e aproximadamente 154 MB, e permanece fora do Git. A [documentação dos dados](../../docs/datasets.md) informa a fonte e o checksum. Salve o arquivo como `bank_fraud.csv` nesta pasta se quiser executar a carga completa.

Use o [roteiro de execução](../../README.md). A função também aceita o arquivo diretamente: `fn_prepara_banco_fraude('/caminho/no/servidor/bank_fraud.csv')`. Ela recria as tabelas do trabalho; use um banco dedicado, separado do projeto de compras e do controle de voo.

