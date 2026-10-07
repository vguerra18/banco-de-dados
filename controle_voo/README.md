# Controle de voo e exercícios de PL/pgSQL

Esta pasta reúne a base e os materiais utilizados nas aulas: pessoas, funcionários, pilotos, aeroportos, aeronaves, voos, passagens e bagagens.

![Modelo de controle de voo](Controle_voo.png)

- `controle_voo.sql`: criação e carga inicial; altere os caminhos `/dados/controle_voo/` para a localização dos CSVs **no servidor**. O início do arquivo descreve a execução.
- `controle_voo2.sql` e `controle_voo3.sql`: roteiros de aula e exemplos de funções, objetos temporários e cursores; executar por etapas.
- `script.sql`, `script2.sql` e `script3.sql`: versões dos exercícios. Algumas funções têm o mesmo nome e são redefinidas entre versões.
- `cursores_exercicios.txt`: enunciado dos exercícios.
- `cursores_mariano.sql`: resolução com configuração de carreira, níveis ANAC e atualização de salários.
- `Listar_cpfs.sql`: exemplo de navegação por cursor.
- `voos.sql`: carga adicional de exemplo, dependente dos IDs da base utilizada na aula.

Crie um banco exclusivo para este tema. Os materiais são históricos: não execute todos os arquivos em sequência como se fossem migrações. `script2.sql` inclui chamadas com erros propositais para demonstrar validações.

