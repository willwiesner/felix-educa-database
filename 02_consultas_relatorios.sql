-- ============================================================================
-- FELIX EDUCA - CONSULTAS ANALÍTICAS E RELATÓRIOS (MySQL / MariaDB)
-- Consultas utilizadas nos relatórios pedagógicos, ranking por matéria,
-- progresso nos conteúdos interativos e auditoria de acesso.
-- ============================================================================

USE `felixeduca_local`;

-- 1. RANKING GERAL DE DESEMPENHO DOS ALUNOS (PONTUAÇÃO E TAXA DE ACERTO)
SELECT 
    a.id_aluno,
    a.nome AS aluno,
    t.nome AS turma,
    COUNT(r.id_resultado) AS atividades_concluidas,
    COALESCE(SUM(r.acertos), 0) AS total_acertos,
    COALESCE(SUM(r.total), 0) AS total_questoes,
    ROUND(
        CASE 
            WHEN SUM(r.total) > 0 THEN (SUM(r.acertos) / SUM(r.total)) * 100 
            ELSE 0 
        END, 2
    ) AS percentual_acerto,
    COALESCE(SUM(r.pontos_conquista), 0) AS pontuacao_total
FROM alunos a
INNER JOIN turmas t ON a.id_turma = t.id_turma
LEFT JOIN resultados r ON a.id_aluno = r.id_aluno
WHERE a.ativo = 1
GROUP BY a.id_aluno, a.nome, t.nome
ORDER BY pontuacao_total DESC, percentual_acerto DESC, a.nome ASC;

-- 2. RANKING DA TURMA FILTRADO POR MATÉRIA (QUERY UTILIZADA EM ranking.php)
SELECT 
    a.id_aluno,
    a.nome AS aluno,
    t.nome AS turma,
    COALESCE(m.nome, 'Todas as matérias') AS materia,
    COALESCE(SUM(r.pontos_conquista), 0) AS total_pontos,
    COUNT(r.id_resultado) AS atividades_concluidas
FROM alunos a
INNER JOIN turmas t ON a.id_turma = t.id_turma
LEFT JOIN atividades atv ON atv.id_turma = a.id_turma AND atv.materia = 'materia-5688ae597fe4f609'
LEFT JOIN materias m ON m.codigo = atv.materia
LEFT JOIN resultados r ON r.id_atividade = atv.id_atividade AND r.id_aluno = a.id_aluno
WHERE a.id_turma = 1 AND a.ativo = 1
GROUP BY a.id_aluno, a.nome, t.nome, m.nome
ORDER BY total_pontos DESC, a.nome ASC, a.id_aluno ASC;

-- 3. RELATÓRIO DE ENTREGAS E APROVEITAMENTO MÉDIO POR ATIVIDADE E TURMA
SELECT 
    atv.id_atividade,
    atv.titulo AS atividade,
    COALESCE(m.nome, atv.materia) AS materia,
    atv.categoria,
    atv.dificuldade,
    t.nome AS turma,
    p.nome AS professor_responsavel,
    COUNT(r.id_resultado) AS total_entregas,
    ROUND(COALESCE(AVG(r.acertos), 0), 2) AS media_acertos,
    ROUND(COALESCE(AVG((r.acertos / NULLIF(r.total, 0)) * 100), 0), 2) AS media_aproveitamento_pct
FROM atividades atv
INNER JOIN turmas t ON atv.id_turma = t.id_turma
INNER JOIN professores p ON atv.id_professor = p.id_professor
LEFT JOIN materias m ON m.codigo = atv.materia
LEFT JOIN resultados r ON atv.id_atividade = r.id_atividade
GROUP BY atv.id_atividade, atv.titulo, m.nome, atv.materia, atv.categoria, atv.dificuldade, t.nome, p.nome
ORDER BY atv.prazo DESC;

-- 4. ACOMPANHAMENTO DE PROGRESSO NOS CONTEÚDOS INTERATIVOS DO SITE
SELECT 
    a.id_aluno,
    a.nome AS aluno,
    t.nome AS turma,
    COUNT(c.id_conclusao) AS conteudos_concluidos,
    (SELECT COUNT(*) FROM conteudos_site) AS total_conteudos_disponiveis,
    ROUND(
        (COUNT(c.id_conclusao) / NULLIF((SELECT COUNT(*) FROM conteudos_site), 0)) * 100, 2
    ) AS progresso_geral_pct
FROM alunos a
INNER JOIN turmas t ON a.id_turma = t.id_turma
LEFT JOIN conclusoes_conteudos_site c ON a.id_aluno = c.id_aluno
WHERE a.ativo = 1
GROUP BY a.id_aluno, a.nome, t.nome
ORDER BY progresso_geral_pct DESC, a.nome ASC;

-- 5. AUDITORIA DE SEGURANÇA: CONTAS COM TENTATIVAS DE LOGIN REGISTRADAS
SELECT 
    email,
    tentativas,
    bloqueado_ate,
    ultima_tentativa
FROM tentativas_login
WHERE tentativas > 0
ORDER BY tentativas DESC, ultima_tentativa DESC;
