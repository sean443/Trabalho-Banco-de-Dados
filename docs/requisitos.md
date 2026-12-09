# Levantamento e Acompanhamento de Requisitos Acadêmicos

Este documento acompanha o status real de todos os requisitos técnicos e acadêmicos do **Sistema de Reserva de Salas e Laboratórios**, separando claramente o que já existe no banco `reservas_salas`, o que está parcialmente encaminhado e o que ainda será implementado.

---

## 1. Requisitos Já Implementados

Estes itens já foram executados no PostgreSQL (`reservas_salas`) e estão versionados nos scripts `01` a `04` de `database/`:

- **REQ-01 — Banco de dados criado e extensão habilitada:** banco `reservas_salas` criado no PostgreSQL 18 com a extensão `btree_gist` ([01_extensions.sql](../database/01_extensions.sql)).
- **REQ-02 — Tipo ENUM para controle de estado:** tipo `status_reserva` com valores `'ATIVA'`, `'CANCELADA'` e `'CONCLUIDA'` ([02_types.sql](../database/02_types.sql)).
- **REQ-03 — Modelo relacional normalizado (6 tabelas):** criação das tabelas `usuario`, `sala`, `recurso`, `sala_recurso`, `reserva` e `log_reserva` com chaves primárias, estrangeiras, `UNIQUE`, `NOT NULL`, `CHECK` e valores padrão ([03_tables.sql](../database/03_tables.sql)).
- **REQ-04 — Garantia física contra conflito de horários:** restrição `reserva_sem_sobreposicao` (`EXCLUDE USING gist`) impedindo reservas com `status = 'ATIVA'` sobrepostas na mesma sala ([04_constraints.sql](../database/04_constraints.sql)).
- **REQ-05 — Coluna de intervalo temporal gerada automaticamente:** atributo `periodo` (`TSTZRANGE GENERATED ALWAYS AS (tstzrange(inicio, fim, '[)')) STORED`) na tabela `reserva`.
- **REQ-06 — Organização inicial do repositório e documentação base:** estrutura de pastas (`database/`, `app/`, `docs/`), `README.md`, `requirements.txt`, `.gitignore` e documentos técnicos iniciais.

---

## 2. Requisitos Parcialmente Implementados

Estes itens já possuem a base estrutural criada, mas ainda dependem de implementações complementares para funcionar por completo:

- **REQ-P01 — Auditoria de operações sobre reservas:**
  - *O que já existe:* tabela `log_reserva` estruturada com `JSONB` (`dados_antigos`, `dados_novos`), `operacao` e FKs em `03_tables.sql`.
  - *O que falta:* criação das trigger functions e triggers em [06_triggers.sql](../database/06_triggers.sql) para gravar logs automaticamente a cada criação/alteração/cancelamento de reserva.
- **REQ-P02 — Regras de integridade na tabela de reservas:**
  - *O que já existe:* `CHECK (fim > inicio)`, `CHECK (quantidade_pessoas > 0)` e `reserva_sem_sobreposicao`.
  - *O que falta:* validação no banco (via função/trigger) para impedir reserva em sala com `ativa = FALSE` e impedir `quantidade_pessoas > sala.capacidade`.
- **REQ-P03 — Otimização e indexação:**
  - *O que já existe:* índice GiST criado automaticamente pela constraint `reserva_sem_sobreposicao` e índices únicos criados pelas chaves primárias e `UNIQUE`.
  - *O que falta:* análise de desempenho e criação de índices adicionais em [08_indexes.sql](../database/08_indexes.sql) após geração da massa de dados.

---

## 3. Requisitos Pendentes

Estes itens **ainda não foram implementados** (os arquivos correspondentes contêm apenas comentários de reserva estrutural):

- **REQ-F01 — Funções armazenadas em PL/pgSQL ([05_functions.sql](../database/05_functions.sql)):**
  - Função de criação de reserva.
  - Função de cancelamento de reserva.
  - Função de cálculo de taxa de ocupação.
- **REQ-F02 — Triggers de auditoria e regras de negócio ([06_triggers.sql](../database/06_triggers.sql)):**
  - Auditoria automática em `log_reserva`.
  - Validação de sala ativa e capacidade máxima da sala.
- **REQ-F03 — Views e Materialized View ([07_views.sql](../database/07_views.sql)):**
  - View de agenda de salas.
  - View de reservas por usuário.
  - Materialized View de ocupação mensal.
- **REQ-F04 — Índices de desempenho ([08_indexes.sql](../database/08_indexes.sql)):**
  - Criação de índices estratégicos e comprovação com `EXPLAIN ANALYZE`.
- **REQ-F05 — Carga inicial e massa de dados ([09_seed.sql](../database/09_seed.sql)):**
  - Dados iniciais de usuários, salas e recursos.
  - Geração de pelo menos **10.000 reservas** consistentes.
- **REQ-F06 — Consultas analíticas ([10_analytics.sql](../database/10_analytics.sql)):**
  - Implementação de cinco consultas analíticas relevantes em SQL puro.
- **REQ-F07 — Segurança, roles e permissões ([11_permissions.sql](../database/11_permissions.sql)):**
  - Criação de roles e atribuição granular de permissões (`GRANT`/`REVOKE`).
- **REQ-F08 — Aplicação Python CLI com SQL puro ([app/](../app/)):**
  - Conexão usando `psycopg` 3 ([app/database.py](../app/database.py)).
  - Criação e cancelamento de reservas ([app/reservations.py](../app/reservations.py)).
  - Consultas e relatórios ([app/reports.py](../app/reports.py)).
  - Interface de linha de comando ([app/main.py](../app/main.py)).
- **REQ-F09 — Execução e registro de testes ([docs/testes.md](./testes.md)):**
  - Execução de testes funcionais, de concorrência/sobreposição e de desempenho, registrando resultados reais obtidos.
