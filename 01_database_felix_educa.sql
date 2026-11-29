-- Importação no banco local padrão do Félix Educa.
-- Para restaurar em outro banco, selecione o destino e remova CREATE DATABASE e USE.

SET @felix_sql_notes_anterior = @@SESSION.sql_notes;
SET SESSION sql_notes = 0;

CREATE DATABASE IF NOT EXISTS `felixeduca_local`
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `felixeduca_local`;

CREATE TABLE IF NOT EXISTS `professores` (
  `id_professor` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `email` varchar(150) NOT NULL,
  `senha_hash` varchar(255) NOT NULL,
  `eh_admin` boolean NOT NULL DEFAULT 0,
  `ativo` boolean NOT NULL DEFAULT 1,
  `data_cadastro` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_professor`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `turmas` (
  `id_turma` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `ano_letivo` varchar(9) NOT NULL,
  `id_professor` int NOT NULL,
  PRIMARY KEY (`id_turma`),
  KEY `idx_turma_professor` (`id_professor`),
  CONSTRAINT `fk_turma_professor` FOREIGN KEY (`id_professor`) REFERENCES `professores` (`id_professor`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `alunos` (
  `id_aluno` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `data_nascimento` date DEFAULT NULL,
  `email` varchar(150) NOT NULL,
  `senha_hash` varchar(255) NOT NULL,
  `ativo` boolean NOT NULL DEFAULT 1,
  `id_turma` int NOT NULL,
  `data_cadastro` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_aluno`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_aluno_turma` (`id_turma`),
  CONSTRAINT `fk_aluno_turma` FOREIGN KEY (`id_turma`) REFERENCES `turmas` (`id_turma`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `atividades` (
  `id_atividade` int NOT NULL AUTO_INCREMENT,
  `materia` varchar(80) NOT NULL,
  `titulo` varchar(150) NOT NULL,
  `categoria` varchar(80) NOT NULL,
  `dificuldade` enum('facil','medio','dificil') NOT NULL,
  `prazo` date NOT NULL,
  `descricao` varchar(300) NOT NULL,
  `id_turma` int NOT NULL,
  `id_professor` int NOT NULL,
  `data_criacao` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_atividade`),
  KEY `idx_atividade_turma` (`id_turma`),
  KEY `idx_atividade_professor` (`id_professor`),
  CONSTRAINT `fk_atividade_professor` FOREIGN KEY (`id_professor`) REFERENCES `professores` (`id_professor`) ON DELETE CASCADE,
  CONSTRAINT `fk_atividade_turma` FOREIGN KEY (`id_turma`) REFERENCES `turmas` (`id_turma`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `perguntas` (
  `id_pergunta` int NOT NULL AUTO_INCREMENT,
  `id_atividade` int NOT NULL,
  `titulo` varchar(150) NOT NULL,
  `texto` text DEFAULT NULL,
  `imagem` longtext DEFAULT NULL,
  `ordem` int NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_pergunta`),
  KEY `idx_pergunta_atividade` (`id_atividade`),
  CONSTRAINT `fk_pergunta_atividade` FOREIGN KEY (`id_atividade`) REFERENCES `atividades` (`id_atividade`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `alternativas` (
  `id_alternativa` int NOT NULL AUTO_INCREMENT,
  `id_pergunta` int NOT NULL,
  `texto` varchar(255) NOT NULL,
  `correta` boolean NOT NULL DEFAULT 0,
  `ordem` int NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_alternativa`),
  KEY `idx_alternativa_pergunta` (`id_pergunta`),
  CONSTRAINT `fk_alternativa_pergunta` FOREIGN KEY (`id_pergunta`) REFERENCES `perguntas` (`id_pergunta`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `anotacoes_professor` (
  `id_anotacao` int NOT NULL AUTO_INCREMENT,
  `id_professor` int NOT NULL,
  `texto` text NOT NULL,
  `data_criacao` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_anotacao`),
  KEY `idx_anotacao_professor` (`id_professor`),
  CONSTRAINT `fk_anotacao_professor` FOREIGN KEY (`id_professor`) REFERENCES `professores` (`id_professor`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `conteudos_site` (
  `codigo` varchar(80) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `titulo` varchar(150) NOT NULL,
  `versao` smallint UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (`codigo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `conclusoes_conteudos_site` (
  `id_conclusao` int NOT NULL AUTO_INCREMENT,
  `id_aluno` int NOT NULL,
  `codigo_conteudo` varchar(80) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `versao` smallint UNSIGNED NOT NULL,
  `concluida_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_conclusao`),
  UNIQUE KEY `uq_conclusao_site` (`id_aluno`,`codigo_conteudo`,`versao`),
  KEY `fk_conclusao_site_conteudo` (`codigo_conteudo`),
  CONSTRAINT `fk_conclusao_site_aluno` FOREIGN KEY (`id_aluno`) REFERENCES `alunos` (`id_aluno`) ON DELETE CASCADE,
  CONSTRAINT `fk_conclusao_site_conteudo` FOREIGN KEY (`codigo_conteudo`) REFERENCES `conteudos_site` (`codigo`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `eventos_calendario` (
  `id_evento` int NOT NULL AUTO_INCREMENT,
  `id_professor` int NOT NULL,
  `data` date NOT NULL,
  `titulo` varchar(100) NOT NULL,
  PRIMARY KEY (`id_evento`),
  KEY `idx_evento_professor` (`id_professor`),
  CONSTRAINT `fk_evento_professor` FOREIGN KEY (`id_professor`) REFERENCES `professores` (`id_professor`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `historico_senhas` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `conta_tipo` varchar(20) NOT NULL,
  `conta_id` int NOT NULL,
  `acao` varchar(30) NOT NULL,
  `exigir_troca` boolean NOT NULL DEFAULT 0,
  `autor_tipo` varchar(20) NOT NULL,
  `autor_id` int NOT NULL,
  `autor_nome` varchar(120) NOT NULL,
  `autor_papel` varchar(20) NOT NULL,
  `criado_em` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_conta_historico` (`conta_tipo`,`conta_id`,`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `limites_recuperacao` (
  `chave` char(64) NOT NULL,
  `inicio` datetime NOT NULL,
  `ultimo` datetime NOT NULL,
  `quantidade` int UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`chave`),
  KEY `idx_limite_inicio` (`inicio`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `materias` (
  `id_materia` int NOT NULL AUTO_INCREMENT,
  `codigo` varchar(80) NOT NULL,
  `nome` varchar(80) NOT NULL,
  `cor` char(7) NOT NULL,
  `id_professor` int DEFAULT NULL,
  PRIMARY KEY (`id_materia`),
  UNIQUE KEY `codigo` (`codigo`),
  UNIQUE KEY `uq_materia_professor_nome` (`id_professor`,`nome`),
  CONSTRAINT `fk_materia_professor` FOREIGN KEY (`id_professor`) REFERENCES `professores` (`id_professor`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `recuperacoes_senha` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `conta_tipo` varchar(20) NOT NULL,
  `conta_id` int NOT NULL,
  `email_hash` char(64) NOT NULL,
  `base_hash` char(64) NOT NULL,
  `senha_hash` varchar(255) DEFAULT NULL,
  `estado` varchar(20) NOT NULL DEFAULT 'enviando',
  `solicitado_em` datetime NOT NULL,
  `expira_em` datetime NOT NULL,
  `mensagem_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_recuperacao_conta` (`conta_tipo`,`conta_id`,`id`),
  KEY `idx_recuperacao_expiracao` (`expira_em`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `resultados` (
  `id_resultado` int NOT NULL AUTO_INCREMENT,
  `id_atividade` int NOT NULL,
  `id_aluno` int NOT NULL,
  `acertos` int NOT NULL,
  `total` int NOT NULL,
  `pontos_conquista` int NOT NULL DEFAULT 0,
  `concluida_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_resultado`),
  UNIQUE KEY `uq_resultado_atividade_aluno` (`id_atividade`,`id_aluno`),
  KEY `idx_resultado_aluno` (`id_aluno`),
  CONSTRAINT `fk_resultado_aluno` FOREIGN KEY (`id_aluno`) REFERENCES `alunos` (`id_aluno`) ON DELETE CASCADE,
  CONSTRAINT `fk_resultado_atividade` FOREIGN KEY (`id_atividade`) REFERENCES `atividades` (`id_atividade`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `tentativas_login` (
  `email` varchar(150) NOT NULL,
  `tentativas` int NOT NULL DEFAULT 0,
  `bloqueado_ate` datetime DEFAULT NULL,
  `ultima_tentativa` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

SET SESSION sql_notes = @felix_sql_notes_anterior;

SET @felix_charset_cliente_anterior = @@SESSION.character_set_client,
    @felix_charset_resultado_anterior = @@SESSION.character_set_results,
    @felix_collation_anterior = @@SESSION.collation_connection;
SET NAMES utf8mb4;

-- Carrega o backup apenas quando todas as tabelas estão vazias.
-- A transação protege a verificação e a importação dos registros.
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
SET @felix_importar_backup = NOT EXISTS (SELECT 1 FROM `professores`)
  AND NOT EXISTS (SELECT 1 FROM `turmas`)
  AND NOT EXISTS (SELECT 1 FROM `alunos`)
  AND NOT EXISTS (SELECT 1 FROM `atividades`)
  AND NOT EXISTS (SELECT 1 FROM `perguntas`)
  AND NOT EXISTS (SELECT 1 FROM `alternativas`)
  AND NOT EXISTS (SELECT 1 FROM `anotacoes_professor`)
  AND NOT EXISTS (SELECT 1 FROM `conteudos_site`)
  AND NOT EXISTS (SELECT 1 FROM `conclusoes_conteudos_site`)
  AND NOT EXISTS (SELECT 1 FROM `eventos_calendario`)
  AND NOT EXISTS (SELECT 1 FROM `historico_senhas`)
  AND NOT EXISTS (SELECT 1 FROM `limites_recuperacao`)
  AND NOT EXISTS (SELECT 1 FROM `materias`)
  AND NOT EXISTS (SELECT 1 FROM `recuperacoes_senha`)
  AND NOT EXISTS (SELECT 1 FROM `resultados`)
  AND NOT EXISTS (SELECT 1 FROM `tentativas_login`);

INSERT INTO `professores` (`id_professor`, `nome`, `email`, `senha_hash`, `eh_admin`, `ativo`, `data_cadastro`)
SELECT `id_professor`, `nome`, `email`, `senha_hash`, `eh_admin`, `ativo`, `data_cadastro`
FROM (
  SELECT 1 AS `id_professor`, 'Administrador' AS `nome`, 'admin@escola.com' AS `email`, '$2y$12$Xt5AGlI8hEI/KaV3InjA9ORiqJKCk3Q2fRGc1bYcnoMgy5GTH326i' AS `senha_hash`, 1 AS `eh_admin`, 1 AS `ativo`, '2026-10-16 07:56:03' AS `data_cadastro`
  UNION ALL SELECT 2, 'Gabriel Viana', 'professor@escola.com', '$2y$12$lF6K4C1ome/mF1LKCyLffe1hYA1PgLs10cEhjrILiG2ZWnW2aJgq6', 0, 1, '2026-10-16 12:05:25'
) AS dados
WHERE @felix_importar_backup;

INSERT INTO `turmas` (`id_turma`, `nome`, `ano_letivo`, `id_professor`)
SELECT 1, '2 Ano B', '2027', 2
WHERE @felix_importar_backup;

INSERT INTO `alunos` (`id_aluno`, `nome`, `data_nascimento`, `email`, `senha_hash`, `ativo`, `id_turma`, `data_cadastro`)
SELECT `id_aluno`, `nome`, `data_nascimento`, `email`, `senha_hash`, `ativo`, `id_turma`, `data_cadastro`
FROM (
  SELECT 1 AS `id_aluno`, 'João Faustinni' AS `nome`, '2015-12-05' AS `data_nascimento`, 'joao.teste@escola.com' AS `email`, '$2y$12$/CBmcWGh34pwqwz99K4/9OfivFmhAPLREbFfiPM.fDfNKr.5XnTvm' AS `senha_hash`, 1 AS `ativo`, 1 AS `id_turma`, '2026-10-16 12:21:53' AS `data_cadastro`
  UNION ALL SELECT 2, 'Lucas Silva', '2016-10-09', 'aluno@escola.com', '$2y$12$Pzpj/rduA.ANZC6WbbEt/uZcAexIT.bI9caH6RNKIPideoFkgLpRK', 1, 1, '2026-10-22 19:18:37'
  UNION ALL SELECT 3, 'Gabriela Souza', '2016-01-04', 'gabriela.teste@escola.com', '$2y$12$CcBic.L7OJc./C1zOE8FNu73N5qSR54xSbQ0cGyaG9.fYvfXUVmdO', 1, 1, '2026-11-22 17:36:16'
) AS dados
WHERE @felix_importar_backup;

INSERT INTO `atividades` (`id_atividade`, `materia`, `titulo`, `categoria`, `dificuldade`, `prazo`, `descricao`, `id_turma`, `id_professor`, `data_criacao`)
SELECT 2, 'materia-5688ae597fe4f609', 'Descoberta do Brasil', 'Leitura', 'dificil', '2027-10-10', 'Leia o texto de apoio e responda às questões.', 1, 2, '2026-10-16 12:33:11'
WHERE @felix_importar_backup;

INSERT INTO `perguntas` (`id_pergunta`, `id_atividade`, `titulo`, `texto`, `imagem`, `ordem`)
SELECT 2, 2, 'Questão 1', 'Em que ano ocorreu a chegada dos portugueses ao Brasil?', NULL, 0
WHERE @felix_importar_backup;

INSERT INTO `alternativas` (`id_alternativa`, `id_pergunta`, `texto`, `correta`, `ordem`)
SELECT `id_alternativa`, `id_pergunta`, `texto`, `correta`, `ordem`
FROM (
  SELECT 5 AS `id_alternativa`, 2 AS `id_pergunta`, '1500' AS `texto`, 1 AS `correta`, 0 AS `ordem`
  UNION ALL SELECT 6, 2, '1822', 0, 1
) AS dados
WHERE @felix_importar_backup;

INSERT INTO `anotacoes_professor` (`id_anotacao`, `id_professor`, `texto`, `data_criacao`)
SELECT 1, 1, 'Revisar atividades de alfabetização da turma 2 Ano B.', '2026-10-22 19:14:30'
WHERE @felix_importar_backup;

INSERT INTO `conteudos_site` (`codigo`, `titulo`, `versao`)
SELECT `codigo`, `titulo`, `versao`
FROM (
  SELECT 'adicao' AS `codigo`, 'Juntando Quantidades' AS `titulo`, 1 AS `versao`
  UNION ALL SELECT 'adjetivos', 'Palavras que Descrevem', 1
  UNION ALL SELECT 'alfabeto-completo', 'O Alfabeto Completo', 1
  UNION ALL SELECT 'animais-letras', 'Animais e Letras', 1
  UNION ALL SELECT 'antes-depois', 'Antes e Depois', 1
  UNION ALL SELECT 'antonimos', 'Palavras com Sentidos Opostos', 1
  UNION ALL SELECT 'aventura-medidas', 'Aventura das Medidas', 1
  UNION ALL SELECT 'aventura-silabas', 'Aventura das Sílabas', 1
  UNION ALL SELECT 'bilhete', 'Entendendo um Bilhete', 1
  UNION ALL SELECT 'calendario', 'Dias, Semanas e Meses', 1
  UNION ALL SELECT 'centenas', 'Conhecendo as Centenas', 1
  UNION ALL SELECT 'comparar', 'Maior, Menor ou Igual', 1
  UNION ALL SELECT 'contando-1-20', 'Contando de 1 até 20', 1
  UNION ALL SELECT 'dezenas', 'Dezenas e Unidades', 1
  UNION ALL SELECT 'dinheiro', 'Contando Reais', 1
  UNION ALL SELECT 'divisao', 'Repartindo Igualmente', 1
  UNION ALL SELECT 'dobro', 'O Dobro', 1
  UNION ALL SELECT 'formas-geometricas', 'Formas Geométricas', 1
  UNION ALL SELECT 'fracoes', 'Partes de um Inteiro', 1
  UNION ALL SELECT 'genero-palavras', 'O ou A?', 1
  UNION ALL SELECT 'horas', 'Lendo as Horas', 1
  UNION ALL SELECT 'leitura-frases', 'Lendo Frases Curtas', 1
  UNION ALL SELECT 'm-antes-p-b', 'M Antes de P e B', 1
  UNION ALL SELECT 'maiusculas', 'Letras Maiúsculas', 1
  UNION ALL SELECT 'metade', 'A Metade', 1
  UNION ALL SELECT 'mt-adicao-troca', 'Adição com Troca', 1
  UNION ALL SELECT 'mt-area', 'Contando a Área', 1
  UNION ALL SELECT 'mt-arredondar', 'Arredondando para a Dezena', 1
  UNION ALL SELECT 'mt-compor', 'Compondo Números', 1
  UNION ALL SELECT 'mt-decompor', 'Decompondo Números', 1
  UNION ALL SELECT 'mt-divisao-resto', 'Divisão com Sobras', 1
  UNION ALL SELECT 'mt-duas-etapas', 'Problemas em Duas Etapas', 1
  UNION ALL SELECT 'mt-fracoes-equivalentes', 'Frações que Valem o Mesmo', 1
  UNION ALL SELECT 'mt-graficos', 'Comparando Barras', 1
  UNION ALL SELECT 'mt-litros', 'Litros e Mililitros', 1
  UNION ALL SELECT 'mt-metros', 'Metros e Centímetros', 1
  UNION ALL SELECT 'mt-milhares', 'Conhecendo os Milhares', 1
  UNION ALL SELECT 'mt-multiplicar-10-100', 'Multiplicando por 10 e 100', 1
  UNION ALL SELECT 'mt-numerador', 'Lendo uma Fração', 1
  UNION ALL SELECT 'mt-perimetro', 'Medindo o Contorno', 1
  UNION ALL SELECT 'mt-quarta-parte', 'A Quarta Parte', 1
  UNION ALL SELECT 'mt-quilos', 'Quilogramas e Gramas', 1
  UNION ALL SELECT 'mt-reta', 'Caminhando na Reta Numérica', 1
  UNION ALL SELECT 'mt-simetria', 'Descobrindo a Simetria', 1
  UNION ALL SELECT 'mt-solidos', 'Sólidos Geométricos', 1
  UNION ALL SELECT 'mt-subtracao-troca', 'Subtração com Troca', 1
  UNION ALL SELECT 'mt-tabelas', 'Lendo uma Tabela', 1
  UNION ALL SELECT 'mt-tabuada-3', 'Tabuada do 3', 1
  UNION ALL SELECT 'mt-tabuada-4', 'Tabuada do 4', 1
  UNION ALL SELECT 'mt-tabuada-6', 'Tabuada do 6', 1
  UNION ALL SELECT 'mt-tabuada-7', 'Tabuada do 7', 1
  UNION ALL SELECT 'mt-tabuada-8', 'Tabuada do 8', 1
  UNION ALL SELECT 'mt-tabuada-9', 'Tabuada do 9', 1
  UNION ALL SELECT 'mt-tres-parcelas', 'Somando Três Quantidades', 1
  UNION ALL SELECT 'mt-triplo', 'Descobrindo o Triplo', 1
  UNION ALL SELECT 'nomes-proprios', 'Nomes Comuns e Próprios', 1
  UNION ALL SELECT 'ordem-alfabetica', 'Palavras em Ordem Alfabética', 1
  UNION ALL SELECT 'ordinais', 'Posições na Fila', 1
  UNION ALL SELECT 'organize-alfabeto', 'Organize o Alfabeto', 1
  UNION ALL SELECT 'pares-impares', 'Pares e Ímpares', 1
  UNION ALL SELECT 'pontuacao', 'Ponto, Pergunta e Emoção', 1
  UNION ALL SELECT 'pt-agudo', 'O Acento Agudo', 1
  UNION ALL SELECT 'pt-aumentativos', 'Palavras no Aumentativo', 1
  UNION ALL SELECT 'pt-ce-ci', 'Sílabas CE e CI', 1
  UNION ALL SELECT 'pt-cedilha', 'Conhecendo o Ç', 1
  UNION ALL SELECT 'pt-ch', 'Palavras com CH', 1
  UNION ALL SELECT 'pt-circunflexo', 'O Acento Circunflexo', 1
  UNION ALL SELECT 'pt-convites', 'Entendendo um Convite', 1
  UNION ALL SELECT 'pt-diminutivos', 'Palavras no Diminutivo', 1
  UNION ALL SELECT 'pt-dissilabos', 'Duas Sílabas', 1
  UNION ALL SELECT 'pt-fabulas', 'Uma Fábula Curta', 1
  UNION ALL SELECT 'pt-futuro', 'Ações no Futuro', 1
  UNION ALL SELECT 'pt-ge-gi', 'Sílabas GE e GI', 1
  UNION ALL SELECT 'pt-gue-gui', 'Sílabas GUE e GUI', 1
  UNION ALL SELECT 'pt-lh', 'Palavras com LH', 1
  UNION ALL SELECT 'pt-ligando-frases', 'Ligando Ideias', 1
  UNION ALL SELECT 'pt-listas', 'Lendo uma Lista', 1
  UNION ALL SELECT 'pt-monossilabos', 'Uma Sílaba Só', 1
  UNION ALL SELECT 'pt-nh', 'Palavras com NH', 1
  UNION ALL SELECT 'pt-noticias', 'Lendo uma Notícia', 1
  UNION ALL SELECT 'pt-passado', 'Ações no Passado', 1
  UNION ALL SELECT 'pt-poemas', 'Versos e Estrofes', 1
  UNION ALL SELECT 'pt-polissilabos', 'Quatro Sílabas ou Mais', 1
  UNION ALL SELECT 'pt-presente', 'Ações no Presente', 1
  UNION ALL SELECT 'pt-pronomes', 'Eu, Tu, Ele e Nós', 1
  UNION ALL SELECT 'pt-que-qui', 'Sílabas QUE e QUI', 1
  UNION ALL SELECT 'pt-receitas', 'Lendo uma Receita', 1
  UNION ALL SELECT 'pt-rr', 'R e RR', 1
  UNION ALL SELECT 'pt-ss', 'Palavras com SS', 1
  UNION ALL SELECT 'pt-til', 'O Som Nasal e o Til', 1
  UNION ALL SELECT 'pt-trissilabos', 'Três Sílabas', 1
  UNION ALL SELECT 'rimas', 'Palavras que Rimam', 1
  UNION ALL SELECT 'separar-silabas', 'Separando as Sílabas', 1
  UNION ALL SELECT 'sequencias', 'Descobrindo Sequências', 1
  UNION ALL SELECT 'singular-plural', 'Um ou Muitos?', 1
  UNION ALL SELECT 'sinonimos', 'Palavras Parecidas no Sentido', 1
  UNION ALL SELECT 'subtracao', 'Tirando Quantidades', 1
  UNION ALL SELECT 'tabuada-2-5', 'Tabuada do 2 e do 5', 1
  UNION ALL SELECT 'verbos', 'Palavras de Ação', 1
  UNION ALL SELECT 'vogais-consoantes', 'Vogais e Consoantes', 1
) AS dados
WHERE @felix_importar_backup;

INSERT INTO `conclusoes_conteudos_site` (`id_conclusao`, `id_aluno`, `codigo_conteudo`, `versao`, `concluida_em`)
SELECT `id_conclusao`, `id_aluno`, `codigo_conteudo`, `versao`, `concluida_em`
FROM (
  SELECT 1 AS `id_conclusao`, 1 AS `id_aluno`, 'alfabeto-completo' AS `codigo_conteudo`, 1 AS `versao`, '2026-10-16 12:28:06' AS `concluida_em`
  UNION ALL SELECT 2, 1, 'vogais-consoantes', 1, '2026-10-16 12:30:25'
) AS dados
WHERE @felix_importar_backup;

INSERT INTO `eventos_calendario` (`id_evento`, `id_professor`, `data`, `titulo`)
SELECT 1, 1, '2026-10-21', 'Avaliação Diagnóstica - 2 Ano B'
WHERE @felix_importar_backup;

INSERT INTO `historico_senhas` (`id`, `conta_tipo`, `conta_id`, `acao`, `exigir_troca`, `autor_tipo`, `autor_id`, `autor_nome`, `autor_papel`, `criado_em`)
SELECT `id`, `conta_tipo`, `conta_id`, `acao`, `exigir_troca`, `autor_tipo`, `autor_id`, `autor_nome`, `autor_papel`, `criado_em`
FROM (
  SELECT 1 AS `id`, 'professor' AS `conta_tipo`, 1 AS `conta_id`, 'recuperacao_email' AS `acao`, 1 AS `exigir_troca`, 'sistema' AS `autor_tipo`, 0 AS `autor_id`, 'Recuperação por e-mail' AS `autor_nome`, 'sistema' AS `autor_papel`, '2026-10-22 18:44:19' AS `criado_em`
  UNION ALL SELECT 2, 'professor', 1, 'troca_propria', 0, 'professor', 1, 'Administrador', 'administrador', '2026-10-22 18:44:39'
  UNION ALL SELECT 3, 'professor', 1, 'recuperacao_email', 1, 'sistema', 0, 'Recuperação por e-mail', 'sistema', '2026-10-22 19:05:32'
  UNION ALL SELECT 4, 'professor', 1, 'troca_propria', 0, 'professor', 1, 'Administrador', 'administrador', '2026-10-22 19:05:42'
  UNION ALL SELECT 5, 'aluno', 2, 'cadastro', 1, 'professor', 1, 'Administrador', 'administrador', '2026-10-22 19:18:37'
  UNION ALL SELECT 6, 'aluno', 2, 'troca_propria', 0, 'aluno', 2, 'Lucas Silva', 'aluno', '2026-10-22 19:19:32'
  UNION ALL SELECT 7, 'aluno', 3, 'cadastro', 1, 'professor', 1, 'Administrador', 'administrador', '2026-11-22 17:36:16'
  UNION ALL SELECT 8, 'aluno', 3, 'recuperacao_email', 1, 'sistema', 0, 'Recuperação por e-mail', 'sistema', '2026-11-22 17:38:08'
  UNION ALL SELECT 9, 'aluno', 3, 'troca_propria', 0, 'aluno', 3, 'Gabriela Souza', 'aluno', '2026-11-22 17:38:33'
) AS dados
WHERE @felix_importar_backup;

INSERT INTO `limites_recuperacao` (`chave`, `inicio`, `ultimo`, `quantidade`)
SELECT `chave`, `inicio`, `ultimo`, `quantidade`
FROM (
  SELECT '1755ca948588fdd5c1b2eea60b041c56bc48a38d963bd93f3823a82588672284' AS `chave`, '2026-11-22 17:32:36' AS `inicio`, '2026-11-22 17:37:09' AS `ultimo`, 3 AS `quantidade`
  UNION ALL SELECT '72f22f9b59da54aa8bdec4a53d4c896265eb5c0690d8681ac150e44a7233ed34', '2026-11-21 22:07:15', '2026-11-21 22:07:15', 1
  UNION ALL SELECT 'e2c5cfaecf691182702cc5619019f1ed5dbe13d99b0cdde211255833db721c01', '2026-11-22 17:32:36', '2026-11-22 17:37:09', 3
  UNION ALL SELECT 'e78061f14d20315002b3fe9b6d860ee1981826994c9bec222943bffc82a9db41', '2026-11-21 22:07:15', '2026-11-21 22:07:15', 1
) AS dados
WHERE @felix_importar_backup;

INSERT INTO `materias` (`id_materia`, `codigo`, `nome`, `cor`, `id_professor`)
SELECT `id_materia`, `codigo`, `nome`, `cor`, `id_professor`
FROM (
  SELECT 1 AS `id_materia`, 'portugues' AS `codigo`, 'Língua Portuguesa' AS `nome`, '#2E7D32' AS `cor`, NULL AS `id_professor`
  UNION ALL SELECT 2, 'matematica', 'Matemática', '#B51F68', NULL
  UNION ALL SELECT 3, 'materia-5688ae597fe4f609', 'História', '#08183A', 1
) AS dados
WHERE @felix_importar_backup;

INSERT INTO `recuperacoes_senha` (`id`, `conta_tipo`, `conta_id`, `email_hash`, `base_hash`, `senha_hash`, `estado`, `solicitado_em`, `expira_em`, `mensagem_id`)
SELECT 3, 'aluno', 3, '0b6978188353cf24b55e6ff785adfe96270745863dc276282f007aee72a813b0', '376b5ce78774ce4d45a6bdd47eaff6070c66028cd7f13531b3bce8b9afc1a1b6', NULL, 'cancelada', '2026-11-22 17:37:09', '2026-11-22 17:57:09', '<202611222037.69129916831@smtp-relay.mailin.fr>'
WHERE @felix_importar_backup;

INSERT INTO `resultados` (`id_resultado`, `id_atividade`, `id_aluno`, `acertos`, `total`, `pontos_conquista`, `concluida_em`)
SELECT 4, 2, 1, 1, 1, 10, '2026-10-16 12:33:31'
WHERE @felix_importar_backup;

INSERT INTO `tentativas_login` (`email`, `tentativas`, `bloqueado_ate`, `ultima_tentativa`)
SELECT `email`, `tentativas`, `bloqueado_ate`, `ultima_tentativa`
FROM (
  SELECT 'aluno@escola.com' AS `email`, 2 AS `tentativas`, NULL AS `bloqueado_ate`, '2026-11-22 17:31:30' AS `ultima_tentativa`
  UNION ALL SELECT 'joao.teste@escola.com', 1, NULL, '2026-10-22 19:19:09'
  UNION ALL SELECT 'gabriela.teste@escola.com', 2, NULL, '2026-11-22 17:37:01'
  UNION ALL SELECT 'professor@escola.com', 1, NULL, '2026-10-22 19:19:04'
  UNION ALL SELECT 'admin@escola.com', 1, NULL, '2026-10-21 14:30:57'
) AS dados
WHERE @felix_importar_backup;

COMMIT;

SET SESSION character_set_client = @felix_charset_cliente_anterior,
    SESSION character_set_results = @felix_charset_resultado_anterior,
    SESSION collation_connection = @felix_collation_anterior;
