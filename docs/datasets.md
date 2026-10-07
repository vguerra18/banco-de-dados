# Dados utilizados

## Compras em shopping

- Fonte indicada no trabalho: [Customer Shopping Dataset — Retail Sales Data](https://www.kaggle.com/datasets/mehmettahiraslan/customer-shopping-dataset).
- Arquivo: `trabalho2/customer_shopping_data.csv`.
- 99.457 registros, 10 colunas; delimitador `,`.
- SHA-256 do arquivo original local: `f14b3afbbac8cf1d373e15c8848a9558a3ea8dffd06c02664d7cd47285edbafd`.

## Transações bancárias

- Fonte indicada no trabalho: [Bank Transaction Fraud Detection Dataset](https://www.kaggle.com/datasets/nafiulislam490/bank-transaction-fraud-detection-dataset).
- Arquivo completo esperado: `outros_trab/trabalhofinal/bank_fraud.csv`.
- 1.000.000 de registros, 26 colunas, 153.807.032 bytes; delimitador `,`.
- SHA-256 do arquivo completo local: `6812bf245e31b64b739df1fc9f6cd25377b08a9822b0246c8ca26ec1a12884ca`.
- Amostra incluída: `bank_fraud_sample.csv`, com os primeiros 1.000 registros. Não é uma amostra aleatória nem representativa para conclusões estatísticas.

Baixe a base pela página original, extraia o CSV e salve-o na pasta do projeto com o nome acima. A plataforma pode solicitar autenticação. Se a versão disponibilizada tiver mudado, confira o cabeçalho e adapte a importação antes de executar.

O arquivo completo permanece local e é ignorado pelo Git: excede o limite de 100 MiB de um arquivo comum no GitHub. Consulte a [documentação oficial de arquivos grandes](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github).

## Base de pessoas e arquivos de apoio

`controle_voo/fakenames.csv` contém a base de pessoas de exemplo utilizada nas aulas, com o cabeçalho característico de dados gerados pelo Fake Name Generator. A origem exata e os termos de uso não estão registrados nos arquivos locais, portanto esta documentação não atribui uma licença a ela.

Os CSVs de funcionários, pilotos, aeromoças, datas, aeroportos e nomes brasileiros também são materiais locais de apoio das aulas. Os campos chamados `password`, `cvv2` e `nationalid` pertencem à estrutura da base de exemplo; não são configurações de acesso deste projeto. A cópia idêntica em `normaliza/fakenames.csv` permanece local, mas não é versionada; `normaliza/fakes.sql` usa a cópia de `controle_voo/`.

Os exemplos de transporte estudantil também devem ser tratados como dados de exercício. Antes de tornar o repositório público, revise autoria, permissões de redistribuição dos datasets e qualquer informação de pessoas presente nos materiais de aula.

