# Resumo da modelagem

Dataset: Customer Shopping Dataset - Retail Sales Data  
CSV: `customer_shopping_data.csv`  
Registros: 99.457  
Colunas originais: 10

## Tabela bruta

`Compras_Bruto`

Recebe o CSV original sem normalizacao:

- `invoice_no`
- `customer_id`
- `gender`
- `age`
- `category`
- `quantity`
- `price`
- `payment_method`
- `invoice_date`
- `shopping_mall`

## Tabelas normalizadas

`Genero_Cliente`

- PK: `id_genero`
- Guarda o genero criptografado e um hash para busca/join.

`Shopping`

- PK: `id_shopping`
- Guarda o nome do shopping criptografado e um hash para busca/join.

`Forma_Pagamento`

- PK: `id_forma_pagamento`
- Guarda a forma de pagamento criptografada e um hash para busca/join.

`Categoria_Produto`

- PK: `id_categoria`
- Guarda a categoria criptografada, hash da categoria e o preco unitario.

`Cliente`

- PK: `id_cliente`
- FK: `id_genero` -> `Genero_Cliente(id_genero)`
- Guarda codigo do cliente e idade criptografados.

`Nota_Fiscal`

- PK: `id_nota`
- FK: `id_cliente` -> `Cliente(id_cliente)`
- FK: `id_shopping` -> `Shopping(id_shopping)`
- FK: `id_forma_pagamento` -> `Forma_Pagamento(id_forma_pagamento)`
- Guarda numero da nota criptografado e data da venda.

`Item_Venda`

- PK: `id_item`
- FK: `id_nota` -> `Nota_Fiscal(id_nota)`
- FK: `id_categoria` -> `Categoria_Produto(id_categoria)`
- Guarda a quantidade comprada.

## View

`VCompras_Normalizadas`

Denormaliza os dados e descriptografa:

- numero da nota
- codigo do cliente
- genero
- idade
- shopping
- forma de pagamento
- categoria

Tambem calcula `valor_total` usando:

```sql
quantidade * preco_unitario
```

## Funcao de performance

`fn_simular_performance_compras`

Cria a tabela `Simulacao_Compras`, monta uma base juntando varias tabelas
normalizadas e replica os dados ate atingir pelo menos 5 milhoes de registros.

Mede:

- insercao sem indices;
- busca sem indices;
- insercao com chave primaria e indices;
- busca com indices.
