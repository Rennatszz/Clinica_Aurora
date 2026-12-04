-- =====================================================================
-- Projeto Integrador — Clínica Integrada Aurora
-- Script 03: consultas SQL que respondem às perguntas do negócio
-- Executar DEPOIS do 01_criacao.sql e do 02_populacao.sql
-- No Supabase, execute uma consulta por vez (selecione o bloco e use
-- "Run selected") para ver o resultado de cada uma.
-- =====================================================================


-- =====================================================================
-- BLOCO 1 — SELECT, WHERE, OPERADORES LÓGICOS, FILTROS E ORDENAÇÃO
-- =====================================================================

-- Consulta 01
-- Enunciado: A recepção precisa informar aos pacientes os procedimentos com
-- valor de referência entre R$ 100,00 e R$ 300,00. Liste o nome e o valor
-- desses procedimentos, do mais caro para o mais barato.
SELECT nome, valor_referencia
FROM procedimento
WHERE valor_referencia BETWEEN 100 AND 300
ORDER BY valor_referencia DESC, nome;

-- Consulta 02
-- Enunciado: A pediatria deseja conhecer os pacientes menores de 18 anos.
-- Liste nome, data de nascimento e idade atual, do mais novo para o mais
-- velho. (O resultado depende da data em que a consulta é executada.)
SELECT nome,
       data_nascimento,
       EXTRACT(YEAR FROM age(CURRENT_DATE, data_nascimento))::int AS idade
FROM paciente
WHERE data_nascimento > CURRENT_DATE - INTERVAL '18 years'
ORDER BY data_nascimento DESC;

-- Consulta 03
-- Enunciado: Liste as consultas canceladas ou com falta do paciente
-- ocorridas entre outubro e novembro de 2026, mostrando o número da
-- consulta, a data, a situação e a observação, em ordem cronológica.
SELECT id_consulta, data_hora_inicio, situacao, observacao
FROM consulta
WHERE situacao IN ('CANCELADA', 'NAO_COMPARECEU')
  AND data_hora_inicio >= DATE '2026-10-01'
  AND data_hora_inicio <  DATE '2026-12-01'
ORDER BY data_hora_inicio;


-- =====================================================================
-- BLOCO 2 — JOIN
-- =====================================================================

-- Consulta 04 (JOIN com cinco tabelas)
-- Enunciado: Quais pacientes possuem consultas agendadas? Liste o paciente,
-- o profissional, a especialidade, a sala e a data/hora de cada consulta
-- agendada, da mais próxima para a mais distante.
SELECT pa.nome  AS paciente,
       pr.nome  AS profissional,
       es.nome  AS especialidade,
       sa.numero AS sala,
       c.data_hora_inicio
FROM consulta c
JOIN paciente      pa ON pa.id_paciente      = c.id_paciente
JOIN profissional  pr ON pr.id_profissional  = c.id_profissional
JOIN especialidade es ON es.id_especialidade = c.id_especialidade
JOIN sala          sa ON sa.id_sala          = c.id_sala
WHERE c.situacao = 'AGENDADA'
ORDER BY c.data_hora_inicio;

-- Consulta 05 (LEFT JOIN)
-- Enunciado: O setor de relacionamento quer contatar os pacientes cadastrados
-- que ainda não realizaram nenhuma consulta. Liste nome, telefone e e-mail.
SELECT pa.nome, pa.telefone, pa.email
FROM paciente pa
LEFT JOIN consulta c ON c.id_paciente = pa.id_paciente
WHERE c.id_consulta IS NULL
ORDER BY pa.nome;

-- Consulta 06 (JOIN com a tabela associativa N:N)
-- Enunciado: Liste os profissionais ativos e as especialidades em que cada
-- um atua, em ordem alfabética de profissional e de especialidade.
SELECT pr.nome AS profissional,
       pr.registro_conselho,
       es.nome AS especialidade
FROM profissional pr
JOIN profissional_especialidade pe ON pe.id_profissional  = pr.id_profissional
JOIN especialidade es              ON es.id_especialidade = pe.id_especialidade
WHERE pr.ativo
ORDER BY pr.nome, es.nome;


-- =====================================================================
-- BLOCO 3 — FUNÇÕES DE AGREGAÇÃO, GROUP BY E HAVING
-- =====================================================================

-- Consulta 07
-- Enunciado: Quantas consultas foram realizadas em cada especialidade?
-- Mostre também as especialidades sem consultas realizadas, com zero.
SELECT es.nome AS especialidade,
       COUNT(c.id_consulta) AS consultas_realizadas
FROM especialidade es
LEFT JOIN consulta c ON c.id_especialidade = es.id_especialidade
                    AND c.situacao = 'REALIZADA'
GROUP BY es.id_especialidade, es.nome
ORDER BY consultas_realizadas DESC, es.nome;

-- Consulta 08 (HAVING)
-- Enunciado: Quais profissionais realizaram pelo menos três consultas?
-- Mostre a quantidade de consultas realizadas por cada um, do maior para o menor.
SELECT pr.nome AS profissional,
       COUNT(*) AS consultas_realizadas
FROM consulta c
JOIN profissional pr ON pr.id_profissional = c.id_profissional
WHERE c.situacao = 'REALIZADA'
GROUP BY pr.id_profissional, pr.nome
HAVING COUNT(*) >= 3
ORDER BY consultas_realizadas DESC, pr.nome;


-- =====================================================================
-- BLOCO 4 — SUBCONSULTAS
-- =====================================================================

-- Consulta 09 (subconsulta escalar)
-- Enunciado: Quais procedimentos têm valor de referência acima da média de
-- todos os procedimentos? Mostre a média e a diferença em relação a ela.
SELECT nome,
       valor_referencia,
       (SELECT ROUND(AVG(valor_referencia), 2) FROM procedimento) AS media_geral,
       valor_referencia - (SELECT ROUND(AVG(valor_referencia), 2) FROM procedimento) AS diferenca
FROM procedimento
WHERE valor_referencia > (SELECT AVG(valor_referencia) FROM procedimento)
ORDER BY valor_referencia DESC;

-- Consulta 10 (subconsulta com IN)
-- Enunciado: Quais pacientes já faltaram a alguma consulta (situação
-- NAO_COMPARECEU)? Liste nome e telefone para que a recepção confirme
-- as próximas consultas com antecedência.
SELECT nome, telefone
FROM paciente
WHERE id_paciente IN (SELECT id_paciente
                      FROM consulta
                      WHERE situacao = 'NAO_COMPARECEU')
ORDER BY nome;


-- =====================================================================
-- BLOCO 5 — CONSULTAS ADICIONAIS DE NEGÓCIO
-- =====================================================================

-- Consulta 11
-- Enunciado: Quais foram os cinco procedimentos mais realizados e quanto
-- cada um arrecadou? Considere quantidade x valor cobrado.
SELECT pc.nome AS procedimento,
       SUM(cp.quantidade) AS vezes_realizado,
       SUM(cp.quantidade * cp.valor_cobrado) AS total_arrecadado
FROM consulta_procedimento cp
JOIN procedimento pc ON pc.id_procedimento = cp.id_procedimento
GROUP BY pc.id_procedimento, pc.nome
ORDER BY vezes_realizado DESC, total_arrecadado DESC
LIMIT 5;

-- Consulta 12
-- Enunciado: Qual é a taxa de cancelamento e de falta de cada profissional?
-- Considere apenas consultas já ocorridas ou canceladas (exclui as agendadas).
SELECT pr.nome AS profissional,
       COUNT(*) AS total_consultas,
       COUNT(*) FILTER (WHERE c.situacao = 'CANCELADA')      AS canceladas,
       COUNT(*) FILTER (WHERE c.situacao = 'NAO_COMPARECEU') AS faltas,
       ROUND(100.0 * COUNT(*) FILTER (WHERE c.situacao IN ('CANCELADA', 'NAO_COMPARECEU'))
             / COUNT(*), 1) AS taxa_percentual
FROM consulta c
JOIN profissional pr ON pr.id_profissional = c.id_profissional
WHERE c.situacao <> 'AGENDADA'
GROUP BY pr.id_profissional, pr.nome
ORDER BY taxa_percentual DESC, pr.nome;
