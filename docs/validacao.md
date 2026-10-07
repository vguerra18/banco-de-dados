# Validação realizada

Verificação em 7 de outubro de 2026, com PostgreSQL 16.15, usando dois bancos exclusivos e `ON_ERROR_STOP=1`.

| Verificação | Resultado |
| --- | --- |
| Carga completa de compras | 99.457 registros importados; funções e view criadas sem erros |
| Roteiro de consultas de compras | Execução concluída sem erros |
| Equivalência entre compras brutas e view | Nenhuma linha faltando ou sobrando |
| Preço unitário por categoria | Diferença zero nas oito categorias da base fornecida |
| Carga bancária de exemplo | 1.000 transações importadas e normalizadas |
| Roteiro de consultas bancárias | Execução concluída sem erros; nenhum relacionamento órfão de cliente ou cidade |
| Simulação bancária com a amostra | 5.000 linhas, cenários com e sem índices e `EXPLAIN ANALYZE` executados sem erros |
| Script Bash de execução | Sintaxe verificada com `bash -n` |
| Links locais da documentação | Nenhum caminho inexistente |
| Arquivos grandes e dados duplicados | Base bancária completa e cópia redundante de pessoas ignoradas pelo Git |

As simulações com milhões de registros e os demais roteiros históricos de aula não foram executados nesta revisão. Os resultados acima verificam a base de compras fornecida e a amostra bancária, e não constituem uma medição de desempenho generalizável ou uma garantia para outros datasets.

