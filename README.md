[README.md](https://github.com/user-attachments/files/35877285/README.md)
# 🏥 Clínica Integrada Aurora — Banco de Dados

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?logo=postgresql&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?logo=supabase&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-modelagem%20e%20consultas-blue)
![Dados](https://img.shields.io/badge/dados-fict%C3%ADcios-lightgrey)

Projeto Integrador da disciplina de **Banco de Dados** — Licenciatura em Computação.
Banco relacional para uma clínica médica fictícia, a **Clínica Integrada Aurora**, com cadastro de pacientes, profissionais, especialidades e salas, além do registro de consultas e dos procedimentos realizados em cada uma.

**Integrantes:** Leonardo Duarte de Souza · Davi Nascimento Faria Cardoso · Renato Cordeiro dos Santos
**Cenário:** 2 — Sistema de clínica médica

---

## 📑 Sumário
- [O problema](#-o-problema)
- [Modelo de dados](#-modelo-de-dados)
- [Regras garantidas pelo próprio banco](#-regras-garantidas-pelo-próprio-banco)
- [Como executar](#-como-executar)
- [Perguntas de negócio respondidas](#-perguntas-de-negócio-respondidas)
- [Testes de integridade](#-testes-de-integridade)
- [Estrutura do repositório](#-estrutura-do-repositório)
- [Documentação](#-documentação)

---

## 🎯 O problema

A clínica controlava tudo em agendas de papel e planilhas separadas, o que causava:

- pacientes cadastrados em duplicidade, com dados divergentes;
- duas consultas na mesma sala e horário, ou o mesmo profissional em dois atendimentos simultâneos;
- consultas marcadas em especialidades em que o profissional não atua;
- falta de registro confiável dos procedimentos realizados e dos valores cobrados;
- impossibilidade de obter números simples para a direção (consultas por especialidade, profissionais que mais atenderam etc.).

**A solução:** um banco centralizado que **impede essas inconsistências por meio de restrições** (chaves, `CHECK`, `UNIQUE` e `EXCLUDE`) e permite consultas SQL de apoio à decisão.

## 🗂️ Modelo de dados

8 tabelas, sendo 2 associativas que resolvem relacionamentos N:N.

```mermaid
erDiagram
    paciente ||--o{ consulta : "realiza"
    sala ||--o{ consulta : "recebe"
    profissional ||--o{ profissional_especialidade : "atua em"
    especialidade ||--o{ profissional_especialidade : "reúne"
    profissional_especialidade ||--o{ consulta : "originam"
    consulta ||--o{ consulta_procedimento : "inclui"
    procedimento ||--o{ consulta_procedimento : "é realizado em"

    paciente {
        bigint id_paciente PK
        varchar nome
        char cpf UK
        date data_nascimento
        varchar telefone
        varchar email
    }
    profissional {
        bigint id_profissional PK
        varchar nome
        varchar registro_conselho UK
        varchar telefone
        varchar email
        boolean ativo
    }
    especialidade {
        bigint id_especialidade PK
        varchar nome UK
        text descricao
    }
    profissional_especialidade {
        bigint id_profissional PK,FK
        bigint id_especialidade PK,FK
    }
    sala {
        bigint id_sala PK
        varchar numero UK
        int andar
        boolean ativa
    }
    consulta {
        bigint id_consulta PK
        bigint id_paciente FK
        bigint id_profissional FK
        bigint id_especialidade FK
        bigint id_sala FK
        timestamp data_hora_inicio
        timestamp data_hora_fim
        varchar situacao
        text observacao
    }
    procedimento {
        bigint id_procedimento PK
        varchar nome UK
        text descricao
        numeric valor_referencia
    }
    consulta_procedimento {
        bigint id_consulta PK,FK
        bigint id_procedimento PK,FK
        int quantidade
        numeric valor_cobrado
    }
```

O DER original, em notação pé de galinha, está em [`documentacao/der.pdf`](documentacao/der.pdf):

![DER da Clínica Integrada Aurora](documentacao/imagens/der.png)

> A `consulta` referencia `profissional_especialidade` por **chave estrangeira composta** (`id_profissional`, `id_especialidade`), o que garante que o profissional só atende nas especialidades em que atua.

## 🛡️ Regras garantidas pelo próprio banco

| Regra | Como o banco garante |
|---|---|
| CPF obrigatório, único e com 11 dígitos | `NOT NULL`, `UNIQUE` e `CHECK` |
| Registro no conselho único por profissional | `UNIQUE` |
| Profissional só atende em suas especialidades | FK composta em `consulta` |
| Sala sem consultas simultâneas | `EXCLUDE` com `tsrange` (extensão `btree_gist`) |
| Profissional sem consultas simultâneas | `EXCLUDE` com `tsrange` |
| Término posterior ao início | `CHECK` |
| Situação ∈ {AGENDADA, REALIZADA, CANCELADA, NAO_COMPARECEU} | `CHECK` |
| Valores não negativos e quantidade maior que zero | `CHECK` |
| Histórico preservado (paciente, procedimento, sala) | `ON DELETE RESTRICT` |

Consultas **canceladas não ocupam horário**, por isso ficam fora das restrições `EXCLUDE`. A tabela completa de regras (RN01 a RN12) e onde cada uma é validada está em [`documentacao/regras_de_negocio.pdf`](documentacao/regras_de_negocio.pdf).

## ▶️ Como executar

Os scripts foram feitos para o **SQL Editor do Supabase** (PostgreSQL) e funcionam em qualquer PostgreSQL 12+ com a extensão `btree_gist`.

1. Crie um projeto em [supabase.com](https://supabase.com) e abra **SQL Editor → New query**.
2. Execute na ordem:

| Ordem | Script | O que faz |
|---|---|---|
| 1 | [`sql/01_criacao.sql`](sql/01_criacao.sql) | Cria as 8 tabelas, restrições e índices (pode ser reexecutado) |
| 2 | [`sql/02_populacao.sql`](sql/02_populacao.sql) | Insere 121 registros fictícios |
| 3 | [`sql/03_consultas.sql`](sql/03_consultas.sql) | 12 consultas de negócio — rode **uma por vez** |
| 4 | [`sql/04_testes.sql`](sql/04_testes.sql) | Testes de integridade e manipulação — rode **um bloco por vez** |
| 5 | [`sql/05_desafio_complementar.sql`](sql/05_desafio_complementar.sql) | *(opcional)* VIEW, CTE, transação e EXPLAIN |

3. Confira a carga: **15 pacientes, 30 consultas e 36 procedimentos realizados**.

## 📊 Perguntas de negócio respondidas

| Pergunta | Consulta | Técnica |
|---|---|---|
| Quais pacientes têm consultas agendadas, com data, profissional e sala? | 04 | JOIN de 5 tabelas |
| Quais pacientes nunca fizeram consulta? | 05 | LEFT JOIN |
| Quantas consultas por especialidade? | 07 | LEFT JOIN + GROUP BY |
| Quais profissionais mais atenderam? | 08 | GROUP BY + HAVING |
| Quais procedimentos mais realizados e quanto arrecadaram? | 11 | SUM + LIMIT |
| Qual a taxa de cancelamento e de falta por profissional? | 12 | `FILTER` |

As demais consultas (01 a 03, 06, 09 e 10) cobrem filtros, ordenação, subconsultas e a tabela associativa N:N. O desafio complementar traz uma view de faturamento mensal, uma CTE de gasto por paciente, uma transação de remarcação e um `EXPLAIN ANALYZE`.

## 🧪 Testes de integridade

O arquivo `04_testes.sql` tem 16 testes que tentam violar o banco de propósito (CPF duplicado, sala ocupada, profissional fora da especialidade, valor negativo, exclusão de registros com histórico etc.). O **erro é o resultado esperado**, e cada tentativa roda dentro de `BEGIN ... ROLLBACK`, então nada é gravado. A Parte 3 demonstra `INSERT`, `UPDATE` e `DELETE` e devolve a base ao estado original.

## 📁 Estrutura do repositório

```
.
├── README.md
├── documentacao/
│   ├── requisitos.pdf            contexto, requisitos funcionais e perguntas gerenciais
│   ├── regras_de_negocio.pdf     regras e onde cada uma é garantida
│   ├── der.pdf                   Diagrama Entidade-Relacionamento
│   ├── modelo_relacional.pdf     tabelas, chaves, N:N e normalização
│   ├── dicionario_de_dados.pdf   colunas, tipos, restrições, ON DELETE e índices
│   ├── clinica_aurora.dbml       modelo para abrir em dbdiagram.io
│   └── imagens/der.png
├── sql/
│   ├── 01_criacao.sql
│   ├── 02_populacao.sql
│   ├── 03_consultas.sql
│   ├── 04_testes.sql
│   └── 05_desafio_complementar.sql
└── evidencias/
    └── capturas_de_tela/         prints da execução no Supabase
```

## 📚 Documentação

- [Requisitos](documentacao/requisitos.pdf)
- [Regras de negócio](documentacao/regras_de_negocio.pdf)
- [DER](documentacao/der.pdf)
- [Modelo relacional](documentacao/modelo_relacional.pdf)
- [Dicionário de dados](documentacao/dicionario_de_dados.pdf)

---

*Todos os dados deste projeto são fictícios.*
