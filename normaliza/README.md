# Views sobre pessoas de exemplo

Exercícios de transformação de tipos, composição do nome completo, cálculo de IMC e classificação em views. São consultas de estudo sobre dados de exemplo.

Em um banco vazio e a partir da raiz do repositório:

```bash
psql -X -v ON_ERROR_STOP=1 -d SEU_BANCO -f normaliza/fakes.sql
psql -X -v ON_ERROR_STOP=1 -d SEU_BANCO -f normaliza/imc.sql
```

`fakes.sql` usa `\copy` do cliente para carregar `controle_voo/fakenames.csv`. A base duplicada nesta pasta fica fora do Git. `aux.txt` contém as faixas utilizadas pelo exercício. A criação da tabela `fake` pressupõe que ela ainda não exista.

