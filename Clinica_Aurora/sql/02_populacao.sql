-- =====================================================================
-- Projeto Integrador — Clínica Integrada Aurora
-- Script 02: população das tabelas com dados FICTÍCIOS
-- Executar DEPOIS do 01_criacao.sql. Pode ser executado mais de uma vez.
-- (os identificadores são gerados automaticamente na ordem de inserção:
--  o primeiro registro de cada tabela recebe id 1, o segundo id 2...)
-- =====================================================================

-- Limpa as tabelas e reinicia a numeração automática (os ids voltam a 1).
-- Assim o script funciona mesmo depois de uma tentativa anterior que falhou
-- e pode ser executado mais de uma vez. ATENÇÃO: apaga os dados existentes.
TRUNCATE TABLE consulta_procedimento, consulta, procedimento, sala,
               profissional_especialidade, especialidade, profissional, paciente
  RESTART IDENTITY CASCADE;

-- Especialidades (ids 1 a 6)
INSERT INTO especialidade (nome, descricao) VALUES
  ('Clínica Geral', 'Atendimento clínico geral e acompanhamento preventivo'),
  ('Cardiologia', 'Diagnóstico e tratamento de doenças do coração'),
  ('Dermatologia', 'Diagnóstico e tratamento de doenças da pele'),
  ('Ortopedia', 'Tratamento de lesões e doenças do sistema musculoesquelético'),
  ('Pediatria', 'Atendimento de crianças e adolescentes'),
  ('Ginecologia', 'Saúde da mulher e exames preventivos');

-- Profissionais (ids 1 a 8) — o profissional 8 foi desligado (ativo = FALSE),
-- mas mantém o histórico de consultas
INSERT INTO profissional (nome, registro_conselho, telefone, email, ativo) VALUES
  ('Helena Marques Duarte', 'CRM 100101', '(34) 98800-1101', 'helena.marques@aurora.exemplo.com', TRUE),
  ('Rafael Teixeira Lima', 'CRM 100102', '(34) 98800-1102', 'rafael.teixeira@aurora.exemplo.com', TRUE),
  ('Beatriz Lacerda Nunes', 'CRM 100103', '(34) 98800-1103', 'beatriz.lacerda@aurora.exemplo.com', TRUE),
  ('Marcelo Vieira Campos', 'CRM 100104', '(34) 98800-1104', 'marcelo.vieira@aurora.exemplo.com', TRUE),
  ('Camila Fontes Ribas', 'CRM 100105', '(34) 98800-1105', 'camila.fontes@aurora.exemplo.com', TRUE),
  ('André Pacheco Moura', 'CRM 100106', '(34) 98800-1106', 'andre.pacheco@aurora.exemplo.com', TRUE),
  ('Juliana Prates Coelho', 'CRM 100107', '(34) 98800-1107', 'juliana.prates@aurora.exemplo.com', TRUE),
  ('Sérgio Amaral Bastos', 'CRM 100108', '(34) 98800-1108', 'sergio.amaral@aurora.exemplo.com', FALSE);

-- Vínculos profissional x especialidade (N:N)
INSERT INTO profissional_especialidade (id_profissional, id_especialidade) VALUES
  (1, 1),
  (1, 2),
  (2, 2),
  (3, 3),
  (4, 4),
  (5, 5),
  (5, 1),
  (6, 4),
  (6, 1),
  (7, 6),
  (8, 3);

-- Salas (ids 1 a 5) — a sala 202 está em reforma (ativa = FALSE)
INSERT INTO sala (numero, andar, ativa) VALUES
  ('101', 1, TRUE),
  ('102', 1, TRUE),
  ('103', 1, TRUE),
  ('201', 2, TRUE),
  ('202', 2, FALSE);

-- Pacientes (ids 1 a 15) — os pacientes 14 e 15 ainda não realizaram consultas
INSERT INTO paciente (nome, cpf, data_nascimento, telefone, email) VALUES
  ('Mariana Costa Ribeiro', '10000000001', '1990-04-12', '(34) 99900-2001', 'mariana.ribeiro@exemplo.com'),
  ('João Pedro Almeida', '10000000002', '1958-11-03', '(34) 99900-2002', 'joao.almeida@exemplo.com'),
  ('Larissa Fernandes Moura', '10000000003', '1995-07-21', '(34) 99900-2003', 'larissa.moura@exemplo.com'),
  ('Pedro Henrique Silva', '10000000004', '2019-02-14', '(34) 99900-2004', 'pedro.silva@exemplo.com'),
  ('Antônio Carlos Nogueira', '10000000005', '1972-09-30', '(34) 99900-2005', 'antonio.nogueira@exemplo.com'),
  ('Fernanda Lopes Barbosa', '10000000006', '1988-01-17', '(34) 99900-2006', 'fernanda.barbosa@exemplo.com'),
  ('Ricardo Mendes Tavares', '10000000007', '1965-05-08', '(34) 99900-2007', 'ricardo.tavares@exemplo.com'),
  ('Patrícia Gomes Rocha', '10000000008', '1980-12-02', '(34) 99900-2008', 'patricia.rocha@exemplo.com'),
  ('Lucas Martins Pereira', '10000000009', '2001-03-25', '(34) 99900-2009', 'lucas.pereira@exemplo.com'),
  ('Aline Souza Freitas', '10000000010', '1993-08-19', '(34) 99900-2010', 'aline.freitas@exemplo.com'),
  ('Sofia Carvalho Dias', '10000000011', '2016-06-11', '(34) 99900-2011', 'sofia.dias@exemplo.com'),
  ('Miguel Araújo Lima', '10000000012', '2021-10-05', '(34) 99900-2012', 'miguel.lima@exemplo.com'),
  ('Débora Rodrigues Pinto', '10000000013', '1985-03-14', '(34) 99900-2013', 'debora.pinto@exemplo.com'),
  ('Thiago Moreira Santos', '10000000014', '1999-09-09', '(34) 99900-2014', 'thiago.santos@exemplo.com'),
  ('Vanessa Cunha Albuquerque', '10000000015', '1977-02-28', '(34) 99900-2015', 'vanessa.albuquerque@exemplo.com');

-- Procedimentos (ids 1 a 10) — o teste ergométrico ainda não foi realizado
INSERT INTO procedimento (nome, descricao, valor_referencia) VALUES
  ('Consulta médica', 'Avaliação clínica realizada pelo profissional', 180.00),
  ('Eletrocardiograma', 'Registro da atividade elétrica do coração', 120.00),
  ('Ecocardiograma', 'Exame de imagem do coração por ultrassom', 350.00),
  ('Biópsia de pele', 'Coleta de fragmento de pele para análise', 280.00),
  ('Crioterapia', 'Aplicação de frio para remoção de lesões de pele', 150.00),
  ('Imobilização ortopédica', 'Colocação de tala ou gesso', 220.00),
  ('Infiltração articular', 'Aplicação de medicamento na articulação', 400.00),
  ('Nebulização', 'Inalação de medicamento', 60.00),
  ('Exame preventivo', 'Coleta para exame citopatológico', 140.00),
  ('Teste ergométrico', 'Avaliação cardíaca em esteira', 300.00);

-- Consultas (ids 1 a 30): realizadas, canceladas, faltas e agendadas
INSERT INTO consulta (id_paciente, id_profissional, id_especialidade, id_sala,
                      data_hora_inicio, data_hora_fim, situacao, observacao) VALUES
  (1, 1, 1, 1, '2026-09-08 08:00', '2026-09-08 08:30', 'REALIZADA', NULL),  -- consulta 1
  (2, 2, 2, 2, '2026-09-08 08:00', '2026-09-08 08:40', 'REALIZADA', 'Hipertensão em acompanhamento'),  -- consulta 2
  (3, 3, 3, 3, '2026-09-10 09:00', '2026-09-10 09:30', 'REALIZADA', 'Lesão no braço esquerdo'),  -- consulta 3
  (4, 5, 5, 1, '2026-09-15 14:00', '2026-09-15 14:30', 'REALIZADA', NULL),  -- consulta 4
  (5, 4, 4, 4, '2026-09-17 10:00', '2026-09-17 10:40', 'REALIZADA', 'Entorse no tornozelo'),  -- consulta 5
  (6, 7, 6, 2, '2026-09-22 15:00', '2026-09-22 15:40', 'REALIZADA', NULL),  -- consulta 6
  (7, 8, 3, 3, '2026-09-24 08:00', '2026-09-24 08:30', 'REALIZADA', NULL),  -- consulta 7
  (1, 2, 2, 2, '2026-10-01 09:00', '2026-10-01 09:40', 'REALIZADA', 'Encaminhada pela clínica geral'),  -- consulta 8
  (8, 6, 4, 4, '2026-10-02 11:00', '2026-10-02 11:40', 'REALIZADA', 'Dor no joelho direito'),  -- consulta 9
  (9, 1, 1, 1, '2026-10-06 08:00', '2026-10-06 08:30', 'CANCELADA', 'Cancelada pelo paciente'),  -- consulta 10
  (10, 5, 1, 1, '2026-10-06 08:00', '2026-10-06 08:30', 'REALIZADA', 'Encaixe no horário cancelado'),  -- consulta 11
  (11, 3, 3, 3, '2026-10-08 13:00', '2026-10-08 13:30', 'NAO_COMPARECEU', NULL),  -- consulta 12
  (2, 1, 2, 2, '2026-10-13 10:00', '2026-10-13 10:40', 'REALIZADA', NULL),  -- consulta 13
  (12, 5, 5, 1, '2026-10-14 14:00', '2026-10-14 14:30', 'REALIZADA', NULL),  -- consulta 14
  (3, 3, 3, 3, '2026-10-20 09:00', '2026-10-20 09:30', 'REALIZADA', 'Retorno com resultado da biópsia'),  -- consulta 15
  (5, 6, 1, 4, '2026-10-21 08:00', '2026-10-21 08:30', 'REALIZADA', NULL),  -- consulta 16
  (13, 7, 6, 2, '2026-10-27 15:00', '2026-10-27 15:40', 'CANCELADA', 'Cancelada pela clínica'),  -- consulta 17
  (6, 4, 4, 4, '2026-11-04 10:00', '2026-11-04 10:40', 'NAO_COMPARECEU', NULL),  -- consulta 18
  (7, 2, 2, 2, '2026-11-05 09:00', '2026-11-05 09:40', 'REALIZADA', NULL),  -- consulta 19
  (8, 1, 1, 1, '2026-11-10 08:00', '2026-11-10 08:30', 'REALIZADA', NULL),  -- consulta 20
  (9, 1, 1, 1, '2026-11-10 08:30', '2026-11-10 09:00', 'REALIZADA', 'Remarcada após cancelamento'),  -- consulta 21
  (10, 3, 3, 3, '2026-11-12 13:00', '2026-11-12 13:30', 'REALIZADA', NULL),  -- consulta 22
  (11, 5, 5, 1, '2026-11-18 14:00', '2026-11-18 14:30', 'NAO_COMPARECEU', NULL),  -- consulta 23
  (1, 4, 4, 4, '2026-11-24 10:00', '2026-11-24 10:40', 'REALIZADA', NULL),  -- consulta 24
  (12, 6, 4, 4, '2026-11-26 11:00', '2026-11-26 11:40', 'CANCELADA', 'Cancelada pelo responsável'),  -- consulta 25
  (4, 5, 5, 1, '2026-12-09 14:00', '2026-12-09 14:30', 'AGENDADA', 'Retorno'),  -- consulta 26
  (13, 7, 6, 2, '2026-12-10 15:00', '2026-12-10 15:40', 'AGENDADA', 'Remarcação da consulta de outubro'),  -- consulta 27
  (2, 2, 2, 2, '2026-12-15 09:00', '2026-12-15 09:40', 'AGENDADA', NULL),  -- consulta 28
  (5, 6, 4, 4, '2026-12-16 10:00', '2026-12-16 10:40', 'AGENDADA', NULL),  -- consulta 29
  (3, 3, 3, 3, '2027-01-12 09:00', '2027-01-12 09:30', 'AGENDADA', NULL);  -- consulta 30

-- Procedimentos realizados em cada consulta (somente consultas REALIZADAS)
-- valor_cobrado = valor unitário praticado (pode ter desconto ou ser zero em retorno)
INSERT INTO consulta_procedimento (id_consulta, id_procedimento, quantidade, valor_cobrado) VALUES
  (1, 1, 1, 180.00),
  (2, 1, 1, 180.00),
  (2, 2, 1, 120.00),
  (2, 3, 1, 350.00),
  (3, 1, 1, 180.00),
  (3, 4, 1, 280.00),
  (4, 1, 1, 150.00),
  (4, 8, 2, 60.00),
  (5, 1, 1, 180.00),
  (5, 6, 1, 220.00),
  (6, 1, 1, 180.00),
  (6, 9, 1, 140.00),
  (7, 1, 1, 180.00),
  (7, 5, 2, 150.00),
  (8, 1, 1, 180.00),
  (8, 2, 1, 120.00),
  (9, 1, 1, 180.00),
  (9, 7, 1, 380.00),
  (11, 1, 1, 180.00),
  (13, 1, 1, 162.00),
  (13, 2, 1, 120.00),
  (14, 1, 1, 180.00),
  (14, 8, 1, 60.00),
  (15, 1, 1, 0.00),
  (15, 5, 1, 150.00),
  (16, 1, 1, 180.00),
  (19, 1, 1, 180.00),
  (19, 3, 1, 350.00),
  (20, 1, 1, 180.00),
  (21, 1, 1, 180.00),
  (21, 2, 1, 120.00),
  (22, 1, 1, 180.00),
  (22, 4, 1, 280.00),
  (24, 1, 1, 180.00),
  (24, 6, 1, 220.00),
  (24, 7, 1, 400.00);
