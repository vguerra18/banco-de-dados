# Exercícios de índices

O nome original da pasta foi preservado. `indices.sql` contém um roteiro de geração de milhões de registros, criação de índices e comparação de planos de consulta com `EXPLAIN ANALYZE`.

Use um banco dedicado. Antes da carga, substitua o caminho absoluto de `listaNomesBrasil.csv` pelo caminho do arquivo **no servidor PostgreSQL**. Execute e observe cada seção separadamente: o roteiro pode consumir bastante disco e redefinir objetos.

`listaNomesBrasil.csv` é a pequena base de apoio que orienta a geração. Não há resultados de desempenho generalizáveis registrados neste repositório.

