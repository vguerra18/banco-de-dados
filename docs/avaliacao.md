# Avaliação técnica do repositório

## Valor como portfólio

O conjunto demonstra prática de SQL além de consultas simples: modelagem de entidades, constraints, carga de arquivos, transformação de dados, funções e cursores em PL/pgSQL, views, `pgcrypto`, índices e `EXPLAIN ANALYZE`. Os projetos de compras e de transações bancárias são as melhores entradas para apresentar essas competências.

A organização original já separava temas, mas faltavam uma página de entrada, identificação dos projetos, requisitos, ordem de execução e uma distinção entre enunciados, respostas e materiais de aula. A documentação adicionada torna esse percurso explícito.

## Ajustes realizados para publicação

- README geral e documentação por pasta, com os projetos principais em destaque.
- `.gitignore` para arquivos locais, backups e bases grandes ou duplicadas.
- Caminho configurável para os CSVs dos projetos principais, sem depender do diretório pessoal do autor.
- Remoção do `DROP INDEX IF EXISTS;` incompleto no roteiro de compras.
- Separação das simulações de milhões de linhas em `performance.sql`.
- Conferências que também funcionam quando a simulação ainda não foi executada.
- Entrada histórica `trabalho_final/script.sql` reutilizando o script principal, evitando manter duas implementações quase idênticas.
- Enunciado de cursores renomeado para `.txt`, pois era texto descritivo.
- Base de pessoas compartilhada entre os exercícios de voo e de views.
- Amostra bancária para permitir uma execução menor sem baixar a base completa.

## Pontos que merecem evolução

### Hipóteses de normalização

No projeto de compras, o preço unitário é obtido pelo maior `price / quantity` de cada categoria. Isso pressupõe um preço único por categoria. Em um modelo de vendas com preços variáveis, o preço praticado deveria ficar no item da venda. O roteiro `consultas.sql` permite conferir se essa hipótese conserva os valores do CSV usado.

Para clientes de compras, a agregação usa `min(gender)` e `min(age)`. No projeto bancário, `DISTINCT ON (customer_id)` escolhe um registro por cliente sem um critério temporal adicional. Se o mesmo cliente tiver atributos divergentes entre transações, essas estratégias podem descartar informação. Vale definir regras de consistência e separar atributos históricos dos atributos atuais.

### Criptografia

As funções demonstram criptografia e descriptografia com `pgcrypto`, mas usam uma chave fixa de exemplo, hashes sem segredo e tabelas brutas em texto claro. As views expõem os dados descriptografados para quem pode consultá-las. Uma evolução para uso real exigiria gerenciamento externo de chaves, controle de acesso e tratamento do ciclo de vida dos dados brutos.

### Desempenho

As comparações são experimentos de aula. A medição com e sem índices altera também a presença da chave primária; envolve múltiplos índices e pode sofrer efeitos de cache, estatísticas e ordem de execução. Não permite atribuir toda diferença a um único índice nem prometer um ganho percentual geral.

Um próximo passo seria repetir as medições, atualizar estatísticas de forma equivalente nos cenários e comparar planos com `EXPLAIN (ANALYZE, BUFFERS)`. Não foram inventados resultados de benchmark para esta publicação.

### Materiais legados

Os exercícios de voo e índices preservam caminhos e sequências de execução do ambiente de aula. Alguns demonstram erros propositalmente ou redefinem as mesmas funções. Leia o roteiro de cada pasta e execute as etapas selecionadas em um banco dedicado.

Os modelos pgModeler contêm definições anteriores das funções; devem ser tratados como registros da modelagem, enquanto os `.sql` principais são a referência executável atual.

## Apresentação no GitHub

Um repositório privado é adequado para guardar e revisar o trabalho. Para usá-lo em uma candidatura, será necessário conceder acesso ao avaliador ou preparar uma versão pública revisada. A existência de um repositório privado, por si só, não torna seu código visível para quem visita o perfil.

