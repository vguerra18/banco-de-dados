# Banco de Dados — estudos e projetos acadêmicos

Repositório de trabalhos e exercícios de Banco de Dados desenvolvidos durante minha formação no IFMS, com foco em **PostgreSQL**, **SQL** e **PL/pgSQL**. Reúne modelagem relacional, importação de CSV, normalização, integridade referencial, views, funções, cursores, criptografia e experimentos de desempenho com índices.

O conteúdo registra meu aprendizado e inclui materiais de apoio das aulas, enunciados e versões de exercícios. Os scripts são exemplos acadêmicos; alguns recriam tabelas e devem ser executados em bancos separados para estudo.

## Projetos em destaque

### Compras em shopping

Em [`trabalho2/`](trabalho2/), uma base com **99.457 compras** é importada para uma tabela bruta e organizada em sete tabelas relacionadas: gênero, shopping, forma de pagamento, categoria, cliente, nota fiscal e item de venda.

- Criptografia simétrica com `pgcrypto` e hashes SHA-256 para relacionamentos.
- View para consultar os dados e calcular o valor das vendas.
- Consultas de conferência da carga e da integridade.
- Simulação opcional com pelo menos 5 milhões de linhas para comparar inserções e buscas com e sem índices.

![Modelo físico do projeto de compras](trabalho2/modelo_fisico.png)

### Transações bancárias e fraude

Em [`outros_trab/trabalhofinal/`](outros_trab/trabalhofinal/), o projeto separa transações, clientes e tabelas de domínio, aplica restrições e cria uma view para exploração de registros de fraude.

- Importação, normalização e criptografia de campos de clientes.
- Consultas de integridade, tipos de fraude e distribuição por cidade e pagamento.
- Amostra incluída com **1.000 transações**; base completa com **1 milhão de linhas** disponível na fonte indicada na documentação.
- Simulação opcional que replica cada transação cinco vezes.

![Modelo físico do projeto bancário](outros_trab/trabalhofinal/modelo_render.png)

## Organização

| Pasta | Conteúdo |
| --- | --- |
| [`trabalho2/`](trabalho2/) | Projeto principal de compras, modelo pgModeler, consultas e desempenho |
| [`outros_trab/trabalhofinal/`](outros_trab/trabalhofinal/) | Projeto de transações bancárias e fraude |
| [`outros_trab/trabalho1/`](outros_trab/trabalho1/) | Modelagem de transporte estudantil e consultas com joins |
| [`controle_voo/`](controle_voo/) | Modelo de voos, dados de aula, funções e cursores |
| [`normaliza/`](normaliza/) | Views e transformações sobre uma base de pessoas de exemplo |
| [`indicies/`](indicies/) | Exercícios de índices e geração de registros; nome original da pasta preservado |
| [`trabalho_final/`](trabalho_final/) | Entrada histórica que encaminha ao projeto de compras |
| [`scripts/`](scripts/) | Configuração do CSV e execução dos dois projetos principais |
| [`docs/`](docs/) | Fontes dos dados, avaliação técnica e validação |

## Como executar os projetos principais

Requisitos: PostgreSQL com a extensão `pgcrypto`, cliente `psql` e Bash. Os dois projetos foram validados com PostgreSQL 16. O pgModeler é opcional para visualizar os arquivos `.dbm`.

Crie **um banco de estudo por projeto**, usando um usuário com permissão para criar bancos, tabelas e a extensão:

```bash
psql -d postgres -c 'CREATE DATABASE portfolio_compras;'
psql -d postgres -c 'CREATE DATABASE portfolio_fraude;'
```

A partir da raiz do repositório:

```bash
bash scripts/executar.sh compras portfolio_compras
bash scripts/executar.sh fraude portfolio_fraude
```

O segundo comando usa a amostra bancária. Para utilizar a base completa:

```bash
bash scripts/executar.sh fraude portfolio_fraude "$PWD/outros_trab/trabalhofinal/bank_fraud.csv"
```

As importações dos projetos principais usam **`COPY` no servidor**. O arquivo deve existir e ser legível no computador em que o PostgreSQL roda; o usuário do banco precisa de permissão para ler arquivos do servidor. O caminho padrão funciona quando cliente e servidor estão nesta mesma máquina. Para servidor remoto ou contêiner, informe o caminho do CSV dentro dele como terceiro argumento. Não coloque senhas na linha de comando: use os mecanismos normais de autenticação do PostgreSQL.

As simulações de desempenho ficam em uma etapa explícita:

```bash
psql -X -v ON_ERROR_STOP=1 -d portfolio_compras -f trabalho2/performance.sql
psql -X -v ON_ERROR_STOP=1 -d portfolio_fraude -f outros_trab/trabalhofinal/performance.sql
```

Esses comandos podem consumir bastante tempo, memória e disco. Com a amostra de fraude serão geradas 5.000 linhas; com o CSV completo, 5 milhões. Os tempos variam conforme hardware, cache e plano de execução.

Execute os roteiros de conferência após a importação:

```bash
psql -X -v ON_ERROR_STOP=1 -d portfolio_compras -f trabalho2/consultas.sql
psql -X -v ON_ERROR_STOP=1 -d portfolio_fraude -f outros_trab/trabalhofinal/consultas.sql
```

Os roteiros também mostram resultados de desempenho quando a simulação já foi executada. Consulte os READMEs das outras pastas antes de executar os materiais de aula.

## Decisões e limitações

A chave `chave_bd2` é didática e aparece no código para tornar o exercício reproduzível. As tabelas brutas também preservam valores sem criptografia e as views os descriptografam. Esse exemplo não representa uma implementação de proteção de dados pronta para produção.

Os modelos `.dbm` e as imagens são registros da modelagem original; as instruções de execução e os arquivos `.sql` são a referência atual. Os modelos contêm versões anteriores das funções.

As hipóteses sobre preço por categoria, atributos de clientes e metodologia de benchmark estão registradas na [avaliação técnica](docs/avaliacao.md). As fontes, tamanhos e instruções para recuperar os dados estão em [datasets](docs/datasets.md).

## Autor e contexto

**Vinícius Guerra Mariano** — estudante do IFMS.

Os trabalhos, versões e materiais de apoio foram mantidos para registrar a evolução dos estudos. As bases de terceiros e os materiais de aula conservam sua autoria original; não foi atribuída uma licença geral a esses conteúdos.

