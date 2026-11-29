# Felix Educa - Arquitetura e Modelagem de Banco de Dados

Este repositório reúne a estrutura do banco de dados que desenvolvi para o **Felix Educa**, meu Trabalho de Conclusão de Curso (TCC) no Técnico em Desenvolvimento de Sistemas pela ETEC Jardim Ângela.

O sistema é uma plataforma web voltada ao apoio pedagógico na alfabetização e matemática inicial (crianças de 4 a 8 anos). Fui responsável por toda a parte de dados do projeto, desde o levantamento das regras de negócio e modelagem conceitual/lógica (MER e DER) até a criação do banco em MySQL e das consultas que alimentam os relatórios do sistema.

## Diagrama Entidade-Relacionamento (DER)
![Diagrama DER](./DER_felix_educa.jpg)

*(O diagrama acima representa o núcleo pedagógico do sistema; no script SQL completo foram implementadas também as tabelas auxiliares de segurança, auditoria e gestão docente).*

## Estrutura e Decisões Técnicas
* **Banco de Dados:** MySQL / MariaDB, projetado para integração direta com o back-end da aplicação web desenvolvido em PHP.
* **Arquitetura (16 Tabelas Relacionais):**
  * **Núcleo Pedagógico:** `professores`, `turmas`, `alunos`, `materias`, `atividades`, `perguntas`, `alternativas`, `resultados`, `conteudos_site` e `conclusoes_conteudos_site`.
  * **Segurança, Auditoria e Gestão:** `historico_senhas`, `recuperacoes_senha`, `limites_recuperacao`, `tentativas_login`, `anotacoes_professor` e `eventos_calendario`.
* **Integridade e Segurança:** Utilizei chaves estrangeiras (`FOREIGN KEY`) com regras de integridade referencial, índices para otimização de busca, transações com isolamento `SERIALIZABLE` na carga inicial, bloqueio de auto-cadastro público, controle de tentativas de login e criptografia de senhas (`password_hash`).
* **Consultas e Relatórios:** Desenvolvi queries em SQL utilizando junções (`JOIN`) e agrupamentos (`GROUP BY`) para calcular automaticamente as taxas de acerto, entregas por aluno e o ranking de desempenho das turmas em tempo real.

## Arquivos do Repositório
* `01_database_felix_educa.sql` - Script completo com a criação do banco, estrutura das 16 tabelas, chaves, índices e dados fictícios de teste.
* `02_consultas_relatorios.sql` - Consultas SQL com `JOIN`, `GROUP BY` e funções de agregação para ranking de alunos, desempenho por turma, progresso de conteúdos e auditoria de acesso.
* `dicionario_dados_felix_educa.pdf` - Documentação detalhada das tabelas, atributos, tipos de dados e restrições.
