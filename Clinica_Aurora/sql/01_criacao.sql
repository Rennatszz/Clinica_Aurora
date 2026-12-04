-- =====================================================================
-- Projeto Integrador — Banco de Dados
-- Cenário 2: Sistema de clínica médica (Clínica Integrada Aurora)
-- Script 01: criação da estrutura (tabelas, chaves, restrições e índices)
-- Executar ANTES do 02_populacao.sql
-- =====================================================================

-- Extensão necessária para a restrição EXCLUDE que impede horários
-- sobrepostos (RN07 e RN08). Disponível no Supabase.
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- Permite executar o script novamente do zero
DROP TABLE IF EXISTS consulta_procedimento CASCADE;
DROP TABLE IF EXISTS consulta CASCADE;
DROP TABLE IF EXISTS procedimento CASCADE;
DROP TABLE IF EXISTS sala CASCADE;
DROP TABLE IF EXISTS profissional_especialidade CASCADE;
DROP TABLE IF EXISTS especialidade CASCADE;
DROP TABLE IF EXISTS profissional CASCADE;
DROP TABLE IF EXISTS paciente CASCADE;

-- ---------------------------------------------------------------------
-- PACIENTE (RN01: CPF obrigatório e único)
-- ---------------------------------------------------------------------
CREATE TABLE paciente (
  id_paciente      BIGINT GENERATED ALWAYS AS IDENTITY,
  nome             VARCHAR(120) NOT NULL,
  cpf              CHAR(11)     NOT NULL,
  data_nascimento  DATE         NOT NULL,
  telefone         VARCHAR(20)  NOT NULL,
  email            VARCHAR(120) NOT NULL,
  CONSTRAINT pk_paciente PRIMARY KEY (id_paciente),
  CONSTRAINT uq_paciente_cpf UNIQUE (cpf),
  CONSTRAINT ck_paciente_cpf_formato CHECK (cpf ~ '^[0-9]{11}$'),
  CONSTRAINT ck_paciente_email CHECK (email LIKE '%_@_%._%'),
  CONSTRAINT ck_paciente_nascimento CHECK (data_nascimento >= DATE '1900-01-01')
);

-- ---------------------------------------------------------------------
-- PROFISSIONAL (RN02: registro no conselho obrigatório e único)
-- ---------------------------------------------------------------------
CREATE TABLE profissional (
  id_profissional    BIGINT GENERATED ALWAYS AS IDENTITY,
  nome               VARCHAR(120) NOT NULL,
  registro_conselho  VARCHAR(20)  NOT NULL,
  telefone           VARCHAR(20)  NOT NULL,
  email              VARCHAR(120) NOT NULL,
  ativo              BOOLEAN      NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_profissional PRIMARY KEY (id_profissional),
  CONSTRAINT uq_profissional_registro UNIQUE (registro_conselho),
  CONSTRAINT ck_profissional_email CHECK (email LIKE '%_@_%._%')
);

-- ---------------------------------------------------------------------
-- ESPECIALIDADE
-- ---------------------------------------------------------------------
CREATE TABLE especialidade (
  id_especialidade  BIGINT GENERATED ALWAYS AS IDENTITY,
  nome              VARCHAR(80) NOT NULL,
  descricao         TEXT,
  CONSTRAINT pk_especialidade PRIMARY KEY (id_especialidade),
  CONSTRAINT uq_especialidade_nome UNIQUE (nome)
);

-- ---------------------------------------------------------------------
-- PROFISSIONAL_ESPECIALIDADE (associativa N:N — RN03)
-- Excluir um profissional remove seus vínculos (CASCADE), mas a exclusão
-- é barrada se algum vínculo já tiver consultas (RESTRICT em consulta).
-- Uma especialidade com profissionais vinculados não pode ser excluída.
-- ---------------------------------------------------------------------
CREATE TABLE profissional_especialidade (
  id_profissional   BIGINT NOT NULL,
  id_especialidade  BIGINT NOT NULL,
  CONSTRAINT pk_profissional_especialidade PRIMARY KEY (id_profissional, id_especialidade),
  CONSTRAINT fk_pe_profissional FOREIGN KEY (id_profissional)
    REFERENCES profissional (id_profissional) ON DELETE CASCADE,
  CONSTRAINT fk_pe_especialidade FOREIGN KEY (id_especialidade)
    REFERENCES especialidade (id_especialidade) ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- SALA
-- ---------------------------------------------------------------------
CREATE TABLE sala (
  id_sala  BIGINT GENERATED ALWAYS AS IDENTITY,
  numero   VARCHAR(10) NOT NULL,
  andar    INTEGER     NOT NULL,
  ativa    BOOLEAN     NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_sala PRIMARY KEY (id_sala),
  CONSTRAINT uq_sala_numero UNIQUE (numero),
  CONSTRAINT ck_sala_andar CHECK (andar >= 0)
);

-- ---------------------------------------------------------------------
-- CONSULTA
-- RN04/RN05: paciente e profissional obrigatórios
-- RN06: FK composta garante que o profissional atua na especialidade
-- RN07: sala sem consultas simultâneas (EXCLUDE)
-- RN08: profissional sem consultas simultâneas (EXCLUDE)
-- RN09: término posterior ao início (CHECK)
-- RN10: situação restrita a quatro valores (CHECK)
-- Consultas CANCELADAS não ocupam horário, por isso ficam fora do EXCLUDE.
-- ---------------------------------------------------------------------
CREATE TABLE consulta (
  id_consulta       BIGINT GENERATED ALWAYS AS IDENTITY,
  id_paciente       BIGINT      NOT NULL,
  id_profissional   BIGINT      NOT NULL,
  id_especialidade  BIGINT      NOT NULL,
  id_sala           BIGINT      NOT NULL,
  data_hora_inicio  TIMESTAMP   NOT NULL,
  data_hora_fim     TIMESTAMP   NOT NULL,
  situacao          VARCHAR(20) NOT NULL DEFAULT 'AGENDADA',
  observacao        TEXT,
  CONSTRAINT pk_consulta PRIMARY KEY (id_consulta),
  CONSTRAINT fk_consulta_paciente FOREIGN KEY (id_paciente)
    REFERENCES paciente (id_paciente) ON DELETE RESTRICT,
  CONSTRAINT fk_consulta_sala FOREIGN KEY (id_sala)
    REFERENCES sala (id_sala) ON DELETE RESTRICT,
  CONSTRAINT fk_consulta_prof_esp FOREIGN KEY (id_profissional, id_especialidade)
    REFERENCES profissional_especialidade (id_profissional, id_especialidade) ON DELETE RESTRICT,
  CONSTRAINT ck_consulta_horario CHECK (data_hora_fim > data_hora_inicio),
  CONSTRAINT ck_consulta_situacao CHECK (situacao IN ('AGENDADA', 'REALIZADA', 'CANCELADA', 'NAO_COMPARECEU')),
  CONSTRAINT ex_consulta_sala_horario EXCLUDE USING gist (
    id_sala WITH =,
    tsrange(data_hora_inicio, data_hora_fim) WITH &&
  ) WHERE (situacao <> 'CANCELADA'),
  CONSTRAINT ex_consulta_profissional_horario EXCLUDE USING gist (
    id_profissional WITH =,
    tsrange(data_hora_inicio, data_hora_fim) WITH &&
  ) WHERE (situacao <> 'CANCELADA')
);

-- ---------------------------------------------------------------------
-- PROCEDIMENTO (RN12: valor de referência não negativo)
-- ---------------------------------------------------------------------
CREATE TABLE procedimento (
  id_procedimento   BIGINT GENERATED ALWAYS AS IDENTITY,
  nome              VARCHAR(120)  NOT NULL,
  descricao         TEXT,
  valor_referencia  NUMERIC(10,2) NOT NULL,
  CONSTRAINT pk_procedimento PRIMARY KEY (id_procedimento),
  CONSTRAINT uq_procedimento_nome UNIQUE (nome),
  CONSTRAINT ck_procedimento_valor CHECK (valor_referencia >= 0)
);

-- ---------------------------------------------------------------------
-- CONSULTA_PROCEDIMENTO (associativa N:N — RN11 e RN12)
-- Os itens pertencem à consulta: excluir a consulta remove seus itens
-- (CASCADE). Um procedimento já utilizado não pode ser excluído.
-- ---------------------------------------------------------------------
CREATE TABLE consulta_procedimento (
  id_consulta      BIGINT        NOT NULL,
  id_procedimento  BIGINT        NOT NULL,
  quantidade       INTEGER       NOT NULL DEFAULT 1,
  valor_cobrado    NUMERIC(10,2) NOT NULL,
  CONSTRAINT pk_consulta_procedimento PRIMARY KEY (id_consulta, id_procedimento),
  CONSTRAINT fk_cp_consulta FOREIGN KEY (id_consulta)
    REFERENCES consulta (id_consulta) ON DELETE CASCADE,
  CONSTRAINT fk_cp_procedimento FOREIGN KEY (id_procedimento)
    REFERENCES procedimento (id_procedimento) ON DELETE RESTRICT,
  CONSTRAINT ck_cp_quantidade CHECK (quantidade > 0),
  CONSTRAINT ck_cp_valor CHECK (valor_cobrado >= 0)
);

-- ---------------------------------------------------------------------
-- ÍNDICES
-- O PostgreSQL cria índices automaticamente para PRIMARY KEY, UNIQUE e
-- para as restrições EXCLUDE (índices GiST por sala e por profissional),
-- mas NÃO para chaves estrangeiras. Os índices abaixo atendem às
-- consultas mais frequentes do sistema.
-- ---------------------------------------------------------------------

-- Histórico de consultas de um paciente (RF08) e junções consulta–paciente
CREATE INDEX idx_consulta_paciente ON consulta (id_paciente);

-- Agenda e relatórios por período (RF08, faturamento por mês)
CREATE INDEX idx_consulta_data_inicio ON consulta (data_hora_inicio);

-- Procedimentos mais realizados: a PK (id_consulta, id_procedimento) não
-- ajuda buscas apenas por id_procedimento, por estar na segunda posição
CREATE INDEX idx_cp_procedimento ON consulta_procedimento (id_procedimento);
