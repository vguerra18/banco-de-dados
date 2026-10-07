# Transporte estudantil

`vinicius_mariano.sql` modela alunos, empresas de transporte, motoristas, linhas e viagens. Inclui dados de exemplo, uma consulta com joins entre cinco tabelas e uma consulta de viagens com problemas.

Execute em um banco vazio dedicado a este exercício:

```bash
psql -X -v ON_ERROR_STOP=1 -d SEU_BANCO -f outros_trab/trabalho1/vinicius_mariano.sql
```

O script registra uma atividade acadêmica e não é uma migração idempotente: sua execução repetida pode encontrar tabelas ou dependências já existentes. A captura de tela preserva o registro visual original do exercício.

