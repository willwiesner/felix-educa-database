# felix-educa-database
Modelagem relacional (MER/DER) e scripts SQL (MySQL) do sistema educacional Felix Educa.

Este repositório reúne a estrutura do banco de dados que desenvolvi para o **Felix Educa**, meu Trabalho de Conclusão de Curso (TCC) no Técnico em Desenvolvimento de Sistemas pela ETEC Jardim Ângela.

O sistema é uma plataforma web voltada ao apoio pedagógico na alfabetização e matemática inicial (crianças de 4 a 8 anos). Fui responsável por toda a parte de dados do projeto, desde o levantamento das regras de negócio e modelagem conceitual/lógica (MER e DER) até a criação do banco em MySQL e das consultas que alimentam os relatórios do sistema.

## Diagrama Entidade-Relacionamento (DER)
![Diagrama DER](./DER_felix_educa.jpeg)

## Estrutura e Decisões Técnicas
* **Banco de Dados:** MySQL, projetado para integração direta com o back-end da aplicação web desenvolvido em PHP.
* **Modelagem:** Estruturei 9 tabelas relacionais normalizadas para conectar os três perfis de acesso do sistema (Administrador, Professor e Aluno), além de turmas, atividades personalizadas, questões, alternativas e o registro de tentativas e pontuações.
* **Integridade e Segurança:** Utilizei chaves estrangeiras (`FOREIGN KEY`) para garantir a consistência entre as tabelas, bloqueei o auto-cadastro público (apenas administradores criam contas) e apliquei criptografia nas senhas utilizando `password_hash` na integração com o PHP.
* **Consultas e Relatórios:** Desenvolvi queries em SQL utilizando junções (`JOIN`) e agrupamentos (`GROUP BY`) para calcular automaticamente as taxas de acerto, entregas por aluno e o ranking de desempenho das turmas em tempo real.

## Arquivos do Repositório
* `01_create_tables.sql` - Script DDL completo com a criação do banco, tabelas, chaves primárias e relacionamentos.
* `02_seed_dados_teste.sql` - Comandos `INSERT` com dados fictícios que criei para validar as consultas e testar o sistema.
* `03_consultas_relatorios.sql` - Principais consultas SQL usadas para gerar os relatórios dos professores e o ranking dos alunos.
* * `dicionario_dados_felix_educa.pdf` - Documentação completa das 9 tabelas, descrevendo atributos, tipos de dados, restrições (`PK`, `FK`, `NOT NULL`) e regras de negócio.
