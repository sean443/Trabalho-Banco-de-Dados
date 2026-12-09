# Arquitetura do Sistema — Reserva de Salas e Laboratórios

Este documento descreve a organização arquitetural planejada para o sistema, explicando como as responsabilidades serão separadas entre o **banco de dados PostgreSQL**, a **aplicação Python** e a **interface de linha de comando (CLI)**.

---

## 1. Visão Geral em Camadas

O projeto adota uma arquitetura em camadas com forte centralização da integridade dos dados no **PostgreSQL 18** e comunicação via **SQL puro** (sem ORM), utilizando o driver `psycopg` (versão 3).

```text
+-------------------------------------------------------+
|  Interface CLI (app/main.py)                          |
|  - Menus, leitura de entrada, exibição de resultados  |
+---------------------------+---------------------------+
                            |
                            v
+-------------------------------------------------------+
|  Módulos de Caso de Uso (Python / SQL Puro)           |
|  - app/reservations.py (criar e cancelar reservas)    |
|  - app/reports.py (agenda, histórico e análises)      |
+---------------------------+---------------------------+
                            |
                            v
+-------------------------------------------------------+
|  Camada de Conexão (app/database.py)                  |
|  - psycopg 3, gerenciamento de conexão e transações   |
+---------------------------+---------------------------+
                            |  SQL puro / chamadas a funções
                            v
+-------------------------------------------------------+
|  Banco de Dados PostgreSQL 18 (reservas_salas)        |
|  - Tabelas, Constraints, GiST, Funções, Triggers,     |
|    Views, Índices e Permissões (pasta database/)      |
+-------------------------------------------------------+
```

---

## 2. Responsabilidade de Cada Bloco

### 2.1. Banco de Dados (`database/`)
O PostgreSQL não atua apenas como repositório passivo de dados, mas como **guardião das regras de integridade e consistência**:
- **Estrutura e Integridade (já implementadas):** tabelas normalizadas (`03_tables.sql`), `ENUM` (`02_types.sql`), chaves primárias/estrangeiras, `CHECK`s e a restrição `EXCLUDE USING gist` (`04_constraints.sql`) que impede sobreposição de reservas ativas mesmo sob acesso concorrente.
- **Lógica e Desempenho (planejadas):** funções PL/pgSQL (`05_functions.sql`), triggers de auditoria e validação (`06_triggers.sql`), views e materialized view (`07_views.sql`), índices (`08_indexes.sql`), carga de testes (`09_seed.sql`), consultas analíticas (`10_analytics.sql`) e controle de acesso por roles (`11_permissions.sql`).

### 2.2. Aplicação Python (`app/database.py`, `app/reservations.py`, `app/reports.py`)
A camada de aplicação em Python (ainda pendente de implementação) será responsável por orquestrar os casos de uso **sem ORM**:
- **`app/database.py`:** abre e fecha conexões com o PostgreSQL via `psycopg` 3, lê credenciais de variáveis de ambiente (`.env`) e garante `commit`/`rollback` transacional.
- **`app/reservations.py`:** executa comandos SQL parametrizados (ou chamadas `SELECT`/`CALL` às funções do banco) para criar e cancelar reservas, capturando exceções do PostgreSQL (como conflito de horário) e convertendo-as em mensagens amigáveis.
- **`app/reports.py`:** executa consultas de leitura (`SELECT`) sobre as views e relatórios analíticos para retornar dados estruturados à CLI.

### 2.3. Interface CLI (`app/main.py`)
A interface de linha de comando será a camada de interação com o usuário final no terminal:
- Exibe o menu principal com as opções disponíveis (ex.: cadastrar reserva, cancelar reserva, consultar agenda da sala, visualizar relatórios).
- Coleta dados digitados pelo usuário e valida formatos básicos (como datas/horas e números inteiros).
- Não contém SQL nem regras de negócio de banco; apenas delega as ações para `reservations.py` e `reports.py` e apresenta as respostas formatadas.

---

## 3. Comunicação entre Aplicação e Banco

A comunicação seguirá três princípios fundamentais de engenharia de software e bancos de dados:

1. **SQL puro e explícito (sem ORM):** todas as queries serão escritas diretamente em SQL padrão/PostgreSQL, permitindo controle total sobre `JOIN`s, funções do banco, views e planos de execução.
2. **Consultas parametrizadas (`%s` no `psycopg` 3):** valores fornecidos pelo usuário nunca serão concatenados em strings SQL, prevenindo ataques de **SQL Injection**.
3. **Integridade garantida pelo SGBD (Fail-Safe):** mesmo se duas instâncias da CLI tentarem reservar a mesma sala no mesmo horário simultaneamente, o PostgreSQL resolverá a concorrência atomicamente por meio da restrição `reserva_sem_sobreposicao`, garantindo que no máximo uma transação seja confirmada.
