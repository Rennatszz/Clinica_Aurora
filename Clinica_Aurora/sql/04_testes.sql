-- =====================================================================
-- Projeto Integrador — Clínica Integrada Aurora
-- Script 04: testes de integridade e manipulação de dados
-- Executar DEPOIS do 01_criacao.sql e do 02_populacao.sql
--
-- COMO EXECUTAR NO SUPABASE
-- Execute UM BLOCO POR VEZ (selecione do BEGIN ao ROLLBACK e use
-- "Run selected"), para ver o erro ou o resultado de cada teste.
-- Nas Partes 1 e 2 o resultado esperado é ERRO: a operação inválida é
-- barrada pelo banco e, como está dentro de BEGIN ... ROLLBACK, nada é
-- gravado na base definitiva.
-- Na Parte 3 as operações são válidas e usam registros criados só para a
-- demonstração; ao final, a base volta ao estado original.
-- =====================================================================


-- =====================================================================
-- PARTE 1 — RESTRIÇÕES DE INTEGRIDADE (operações inválidas)
-- =====================================================================

-- T01 — RN01: CPF duplicado
-- Esperado: ERRO de UNIQUE (uq_paciente_cpf) — o CPF 10000000001 já pertence
-- a Mariana Costa Ribeiro
BEGIN;
INSERT INTO paciente (nome, cpf, data_nascimento, telefone, email)
VALUES ('Paciente Duplicado', '10000000001', '1990-01-01', '(34) 99999-0000', 'duplicado@exemplo.com');
ROLLBACK;

-- T02 — CPF em formato inválido (com pontuação e dígitos faltando)
-- Esperado: ERRO de CHECK (ck_paciente_cpf_formato)
BEGIN;
INSERT INTO paciente (nome, cpf, data_nascimento, telefone, email)
VALUES ('Paciente CPF Inválido', '123.456.78', '1990-01-01', '(34) 99999-0000', 'cpf@exemplo.com');
ROLLBACK;

-- T03 — RN02: registro no conselho duplicado
-- Esperado: ERRO de UNIQUE (uq_profissional_registro)
BEGIN;
INSERT INTO profissional (nome, registro_conselho, telefone, email)
VALUES ('Profissional Duplicado', 'CRM 100101', '(34) 98800-0000', 'dup@aurora.exemplo.com');
ROLLBACK;

-- T04 — RN04: consulta para paciente inexistente
-- Esperado: ERRO de FOREIGN KEY (fk_consulta_paciente)
BEGIN;
INSERT INTO consulta (id_paciente, id_profissional, id_especialidade, id_sala, data_hora_inicio, data_hora_fim)
VALUES (9999, 1, 1, 1, '2026-12-21 08:00', '2026-12-21 08:30');
ROLLBACK;

-- T05 — RN06: consulta de Cardiologia (especialidade 2) com a profissional
-- Beatriz Lacerda Nunes (id 3), que atua apenas em Dermatologia
-- Esperado: ERRO de FOREIGN KEY composta (fk_consulta_prof_esp)
BEGIN;
INSERT INTO consulta (id_paciente, id_profissional, id_especialidade, id_sala, data_hora_inicio, data_hora_fim)
VALUES (1, 3, 2, 3, '2026-12-21 08:00', '2026-12-21 08:30');
ROLLBACK;

-- T06 — RN07: sala ocupada
-- A sala 102 (id 2) já tem consulta agendada em 15/12/2026 das 09:00 às 09:40.
-- Tentativa de outra consulta, com outra profissional, das 09:20 às 10:00.
-- Esperado: ERRO de EXCLUDE (ex_consulta_sala_horario)
BEGIN;
INSERT INTO consulta (id_paciente, id_profissional, id_especialidade, id_sala, data_hora_inicio, data_hora_fim)
VALUES (6, 7, 6, 2, '2026-12-15 09:20', '2026-12-15 10:00');
ROLLBACK;

-- T07 — RN08: profissional em dois atendimentos ao mesmo tempo
-- Rafael Teixeira Lima (id 2) já atende em 15/12/2026 às 09:00 na sala 102;
-- tentativa de agendá-lo no mesmo horário em outra sala (103).
-- Esperado: ERRO de EXCLUDE (ex_consulta_profissional_horario)
BEGIN;
INSERT INTO consulta (id_paciente, id_profissional, id_especialidade, id_sala, data_hora_inicio, data_hora_fim)
VALUES (7, 2, 2, 3, '2026-12-15 09:20', '2026-12-15 10:00');
ROLLBACK;

-- T08 — RN09: término anterior ao início
-- Esperado: ERRO de CHECK (ck_consulta_horario)
BEGIN;
INSERT INTO consulta (id_paciente, id_profissional, id_especialidade, id_sala, data_hora_inicio, data_hora_fim)
VALUES (1, 1, 1, 1, '2026-12-21 09:00', '2026-12-21 08:30');
ROLLBACK;

-- T09 — RN10: situação fora do domínio permitido
-- Esperado: ERRO de CHECK (ck_consulta_situacao)
BEGIN;
INSERT INTO consulta (id_paciente, id_profissional, id_especialidade, id_sala, data_hora_inicio, data_hora_fim, situacao)
VALUES (1, 1, 1, 1, '2026-12-21 08:00', '2026-12-21 08:30', 'PENDENTE');
ROLLBACK;

-- T10 — RN12: quantidade zero em um procedimento realizado
-- Esperado: ERRO de CHECK (ck_cp_quantidade)
BEGIN;
INSERT INTO consulta_procedimento (id_consulta, id_procedimento, quantidade, valor_cobrado)
VALUES (1, 2, 0, 120.00);
ROLLBACK;

-- T11 — RN12: valor de referência negativo
-- Esperado: ERRO de CHECK (ck_procedimento_valor)
BEGIN;
INSERT INTO procedimento (nome, valor_referencia)
VALUES ('Procedimento Inválido', -50.00);
ROLLBACK;

-- T12 — Teste de controle (operação VÁLIDA): uma consulta CANCELADA pode
-- ficar no mesmo horário de outra, pois não ocupa a sala.
-- Esperado: SUCESSO, 1 linha inserida (desfeita pelo ROLLBACK)
BEGIN;
INSERT INTO consulta (id_paciente, id_profissional, id_especialidade, id_sala, data_hora_inicio, data_hora_fim, situacao)
VALUES (6, 7, 6, 2, '2026-12-15 09:20', '2026-12-15 10:00', 'CANCELADA')
RETURNING id_consulta, id_sala, data_hora_inicio, situacao;
ROLLBACK;


-- =====================================================================
-- PARTE 2 — INTEGRIDADE REFERENCIAL NA EXCLUSÃO (ON DELETE)
-- =====================================================================

-- T13 — Excluir paciente com histórico de consultas (ON DELETE RESTRICT)
-- Esperado: ERRO de FOREIGN KEY (fk_consulta_paciente)
BEGIN;
DELETE FROM paciente WHERE id_paciente = 1;
ROLLBACK;

-- T14 — Excluir procedimento já realizado (ON DELETE RESTRICT)
-- Esperado: ERRO de FOREIGN KEY (fk_cp_procedimento)
BEGIN;
DELETE FROM procedimento WHERE id_procedimento = 1;
ROLLBACK;

-- T15 — Excluir o profissional desligado (id 8), que tem consulta no histórico.
-- O CASCADE tenta remover seu vínculo em profissional_especialidade, mas o
-- vínculo é usado por uma consulta (RESTRICT), então a exclusão é barrada.
-- Esperado: ERRO de FOREIGN KEY (fk_consulta_prof_esp)
BEGIN;
DELETE FROM profissional WHERE id_profissional = 8;
ROLLBACK;

-- T16 — Excluir especialidade com profissionais vinculados (ON DELETE RESTRICT)
-- Esperado: ERRO de FOREIGN KEY (fk_pe_especialidade)
BEGIN;
DELETE FROM especialidade WHERE id_especialidade = 6;
ROLLBACK;


-- =====================================================================
-- PARTE 3 — MANIPULAÇÃO DE DADOS (INSERT, UPDATE, DELETE)
-- Execute os comandos em sequência, um de cada vez, com a consulta de
-- confirmação logo depois de cada operação.
-- =====================================================================

-- M1 — INSERT: cadastro de um novo paciente
INSERT INTO paciente (nome, cpf, data_nascimento, telefone, email)
VALUES ('Paciente Demonstração', '10000000099', '2000-05-20', '(34) 99900-2099', 'demonstracao@exemplo.com');

-- Confirmação M1
SELECT id_paciente, nome, cpf, email FROM paciente WHERE cpf = '10000000099';

-- M2 — INSERT: agendamento de consulta para o novo paciente
-- (Clínica Geral com Helena Marques Duarte, sala 101, em 01/12/2026)
INSERT INTO consulta (id_paciente, id_profissional, id_especialidade, id_sala, data_hora_inicio, data_hora_fim)
SELECT id_paciente, 1, 1, 1, '2026-12-01 10:00', '2026-12-01 10:30'
FROM paciente WHERE cpf = '10000000099';

-- Confirmação M2 (situação AGENDADA atribuída pelo DEFAULT)
SELECT c.id_consulta, p.nome, c.data_hora_inicio, c.situacao
FROM consulta c JOIN paciente p ON p.id_paciente = c.id_paciente
WHERE p.cpf = '10000000099';

-- M3 — UPDATE: a consulta foi realizada
UPDATE consulta
SET situacao = 'REALIZADA', observacao = 'Consulta de demonstração'
WHERE id_paciente = (SELECT id_paciente FROM paciente WHERE cpf = '10000000099');

-- M4 — INSERT: registro do procedimento realizado na consulta
INSERT INTO consulta_procedimento (id_consulta, id_procedimento, quantidade, valor_cobrado)
SELECT c.id_consulta, 1, 1, 180.00
FROM consulta c JOIN paciente p ON p.id_paciente = c.id_paciente
WHERE p.cpf = '10000000099';

-- Confirmação M3 e M4
SELECT c.id_consulta, c.situacao, c.observacao, pc.nome AS procedimento, cp.valor_cobrado
FROM consulta c
JOIN paciente p ON p.id_paciente = c.id_paciente
JOIN consulta_procedimento cp ON cp.id_consulta = c.id_consulta
JOIN procedimento pc ON pc.id_procedimento = cp.id_procedimento
WHERE p.cpf = '10000000099';

-- M5 — DELETE: exclusão da consulta de demonstração.
-- O item em consulta_procedimento é removido automaticamente (ON DELETE CASCADE).
DELETE FROM consulta
WHERE id_paciente = (SELECT id_paciente FROM paciente WHERE cpf = '10000000099');

-- Confirmação M5 (esperado: 0 consultas e 0 procedimentos do paciente)
SELECT
  (SELECT COUNT(*) FROM consulta c JOIN paciente p ON p.id_paciente = c.id_paciente
    WHERE p.cpf = '10000000099') AS consultas_restantes,
  (SELECT COUNT(*) FROM consulta_procedimento cp
     JOIN consulta c ON c.id_consulta = cp.id_consulta
     JOIN paciente p ON p.id_paciente = c.id_paciente
    WHERE p.cpf = '10000000099') AS procedimentos_restantes;

-- M6 — DELETE: exclusão do paciente, agora sem consultas (permitida)
DELETE FROM paciente WHERE cpf = '10000000099';

-- Confirmação M6 (esperado: nenhuma linha) e totais da base, iguais aos da população
SELECT * FROM paciente WHERE cpf = '10000000099';

SELECT (SELECT COUNT(*) FROM paciente) AS pacientes,
       (SELECT COUNT(*) FROM consulta) AS consultas,
       (SELECT COUNT(*) FROM consulta_procedimento) AS procedimentos_realizados;
