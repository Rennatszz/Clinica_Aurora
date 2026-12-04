-- =====================================================================
-- Projeto Integrador — Clínica Integrada Aurora
-- Script 05 (opcional): desafio complementar
-- VIEW, CTE (WITH), transação com mais de uma operação e EXPLAIN
-- Executar DEPOIS dos scripts 01 e 02. No Supabase, um bloco por vez.
-- =====================================================================

-- D1 — VIEW: relatório de faturamento mensal
-- Pergunta: qual foi o faturamento da clínica em cada mês?
CREATE OR REPLACE VIEW vw_faturamento_mensal AS
SELECT DATE_TRUNC('month', c.data_hora_inicio)::date AS mes,
       COUNT(DISTINCT c.id_consulta)                AS consultas_realizadas,
       SUM(cp.quantidade * cp.valor_cobrado)        AS faturamento
FROM consulta c
JOIN consulta_procedimento cp ON cp.id_consulta = c.id_consulta
WHERE c.situacao = 'REALIZADA'
GROUP BY DATE_TRUNC('month', c.data_hora_inicio);

SELECT * FROM vw_faturamento_mensal ORDER BY mes;


-- D2 — CTE (WITH): pacientes que gastaram acima da média
-- Pergunta: quais pacientes tiveram gasto total acima da média dos pacientes
-- atendidos? (apoia ações de relacionamento e fidelização)
WITH gasto_por_paciente AS (
  SELECT p.id_paciente, p.nome,
         SUM(cp.quantidade * cp.valor_cobrado) AS gasto_total
  FROM paciente p
  JOIN consulta c ON c.id_paciente = p.id_paciente
  JOIN consulta_procedimento cp ON cp.id_consulta = c.id_consulta
  GROUP BY p.id_paciente, p.nome
),
media AS (
  SELECT ROUND(AVG(gasto_total), 2) AS media_gasto FROM gasto_por_paciente
)
SELECT g.nome, g.gasto_total, m.media_gasto
FROM gasto_por_paciente g CROSS JOIN media m
WHERE g.gasto_total > m.media_gasto
ORDER BY g.gasto_total DESC;


-- D3 — Transação com mais de uma operação: remarcação de consulta
-- A remarcação exige duas operações que devem acontecer juntas: cancelar a
-- consulta original (id 28, João Pedro Almeida, 15/12/2026) e criar a nova.
-- Se qualquer uma falhar, nenhuma é gravada. Aqui a transação termina com
-- ROLLBACK para não alterar a base; em uso real, terminaria com COMMIT.
BEGIN;

UPDATE consulta
SET situacao = 'CANCELADA', observacao = 'Remarcada a pedido do paciente'
WHERE id_consulta = 28;

INSERT INTO consulta (id_paciente, id_profissional, id_especialidade, id_sala,
                      data_hora_inicio, data_hora_fim, observacao)
VALUES (2, 2, 2, 2, '2026-12-17 09:00', '2026-12-17 09:40', 'Remarcação da consulta 28');

SELECT id_consulta, data_hora_inicio, situacao, observacao
FROM consulta WHERE id_paciente = 2 AND data_hora_inicio >= '2026-12-01'
ORDER BY data_hora_inicio;

ROLLBACK;


-- D4 — EXPLAIN: plano de execução do histórico de um paciente
-- Com poucos registros, o PostgreSQL pode preferir ler a tabela inteira
-- (Seq Scan), pois é mais barato que usar o índice. O comando SET abaixo
-- desliga essa opção apenas nesta sessão, para mostrar que o índice
-- idx_consulta_paciente pode ser usado (Index Scan / Bitmap Index Scan).
EXPLAIN ANALYZE
SELECT id_consulta, data_hora_inicio, situacao
FROM consulta
WHERE id_paciente = 3;

SET enable_seqscan = off;

EXPLAIN ANALYZE
SELECT id_consulta, data_hora_inicio, situacao
FROM consulta
WHERE id_paciente = 3;

RESET enable_seqscan;
