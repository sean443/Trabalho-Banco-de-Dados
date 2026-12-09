# Modelagem de Dados — Sistema de Reserva de Salas e Laboratórios

Este documento descreve a modelagem relacional atualmente implementada no banco de dados `reservas_salas` (PostgreSQL 18), correspondente aos scripts [02_types.sql](../database/02_types.sql), [03_tables.sql](../database/03_tables.sql) e [04_constraints.sql](../database/04_constraints.sql).

---

## 1. Visão Geral das Tabelas

O modelo atual é composto por **seis tabelas**:

1. `usuario`
2. `sala`
3. `recurso`
4. `sala_recurso`
5. `reserva`
6. `log_reserva`

---

## 2. Descrição Detalhada de Cada Tabela

### 2.1. `usuario`
- **Responsabilidade:** Armazenar os dados cadastrais das pessoas autorizadas a solicitar ou gerenciar reservas de salas e laboratórios.
- **Atributos e restrições:**
  - `usuario_id`: `SERIAL` — **Chave Primária (PK)**. Identificador único interno do usuário.
  - `nome`: `VARCHAR(100) NOT NULL` — Nome completo do usuário.
  - `email`: `VARCHAR(150) NOT NULL UNIQUE` — E-mail institucional/pessoal; não pode repetir.
  - `matricula`: `VARCHAR(30) NOT NULL UNIQUE` — Código de matrícula institucional; não pode repetir.
  - `tipo_usuario`: `VARCHAR(30) NOT NULL` — Perfil/categoria do usuário (ex.: aluno, professor, técnico).

### 2.2. `sala`
- **Responsabilidade:** Representar os espaços físicos disponíveis para agendamento (salas de aula, laboratórios, auditórios etc.).
- **Atributos e restrições:**
  - `sala_id`: `SERIAL` — **Chave Primária (PK)**.
  - `nome`: `VARCHAR(100) NOT NULL UNIQUE` — Nome ou código identificador da sala; não pode repetir.
  - `capacidade`: `INTEGER NOT NULL CHECK (capacidade > 0)` — Lotação máxima permitida; obrigatoriamente positiva.
  - `tipo`: `VARCHAR(50) NOT NULL` — Classificação do espaço (ex.: laboratório de informática, sala teórica).
  - `localizacao`: `VARCHAR(100)` — Bloco, andar ou prédio (opcional).
  - `ativa`: `BOOLEAN NOT NULL DEFAULT TRUE` — Indica se a sala está habilitada para receber reservas.

### 2.3. `recurso`
- **Responsabilidade:** Catalogar os tipos de equipamentos ou infraestruturas que podem existir nas salas (ex.: projetor, quadro interativo, computadores, ar-condicionado).
- **Atributos e restrições:**
  - `recurso_id`: `SERIAL` — **Chave Primária (PK)**.
  - `nome`: `VARCHAR(100) NOT NULL UNIQUE` — Nome do recurso.
  - `descricao`: `TEXT` — Descrição técnica detalhada do recurso (opcional).

### 2.4. `sala_recurso`
- **Responsabilidade:** Tabela associativa que registra quais recursos estão instalados em cada sala e em qual quantidade.
- **Atributos e restrições:**
  - `sala_id`: `INTEGER NOT NULL` — Parte da **PK composta** e **FK** para `sala(sala_id)` com `ON DELETE CASCADE`.
  - `recurso_id`: `INTEGER NOT NULL` — Parte da **PK composta** e **FK** para `recurso(recurso_id)` com `ON DELETE RESTRICT`.
  - `quantidade`: `INTEGER NOT NULL DEFAULT 1 CHECK (quantidade > 0)` — Quantidade daquele recurso naquela sala específica.
  - **Chave Primária Composta:** `PRIMARY KEY (sala_id, recurso_id)` — Impede que o mesmo recurso seja cadastrado em duplicidade para a mesma sala.

### 2.5. `reserva`
- **Responsabilidade:** Registrar cada agendamento feito por um usuário para uma sala em um intervalo de tempo definido.
- **Atributos e restrições:**
  - `reserva_id`: `SERIAL` — **Chave Primária (PK)**.
  - `usuario_id`: `INTEGER NOT NULL` — **FK** para `usuario(usuario_id)` com `ON DELETE RESTRICT`.
  - `sala_id`: `INTEGER NOT NULL` — **FK** para `sala(sala_id)` com `ON DELETE RESTRICT`.
  - `inicio`: `TIMESTAMPTZ NOT NULL` — Data e hora de início (com fuso horário).
  - `fim`: `TIMESTAMPTZ NOT NULL` — Data e hora de término (com fuso horário).
  - `periodo`: `TSTZRANGE GENERATED ALWAYS AS (tstzrange(inicio, fim, '[)')) STORED` — Coluna gerada e armazenada automaticamente representando o intervalo `[inicio, fim)`.
  - `status`: `status_reserva NOT NULL DEFAULT 'ATIVA'` — Estado da reserva (`ATIVA`, `CANCELADA` ou `CONCLUIDA`).
  - `quantidade_pessoas`: `INTEGER NOT NULL CHECK (quantidade_pessoas > 0)` — Quantidade prevista de participantes.
  - `criada_em`: `TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP` — Carimbo temporal de criação do registro.
  - **Restrição de tabela:** `CHECK (fim > inicio)` — Garante intervalo temporal válido e positivo.
  - **Restrição de exclusão (`04_constraints.sql`):** `reserva_sem_sobreposicao` (`EXCLUDE USING gist (sala_id WITH =, periodo WITH &&) WHERE (status = 'ATIVA')`) — Impede conflito de horários entre reservas ativas na mesma sala.

### 2.6. `log_reserva`
- **Responsabilidade:** Armazenar a trilha de auditoria das operações realizadas sobre as reservas (criação, cancelamento, conclusão ou alteração).
- **Atributos e restrições:**
  - `log_id`: `SERIAL` — **Chave Primária (PK)**.
  - `reserva_id`: `INTEGER NOT NULL` — **FK** para `reserva(reserva_id)` com `ON DELETE RESTRICT`.
  - `usuario_id`: `INTEGER` — **FK** para `usuario(usuario_id)` com `ON DELETE SET NULL` (permite manter o histórico mesmo se um usuário for excluído no futuro).
  - `operacao`: `VARCHAR(30) NOT NULL` — Tipo da operação registrada (ex.: `INSERT`, `CANCELAMENTO`, `UPDATE`).
  - `dados_antigos`: `JSONB` — Estado anterior do registro em JSON binário (nulo em inserções).
  - `dados_novos`: `JSONB` — Novo estado do registro em JSON binário.
  - `data_operacao`: `TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP` — Momento exato em que o log foi gravado.

> **Nota importante de projeto:** Como `log_reserva.reserva_id` utiliza `ON DELETE RESTRICT`, uma reserva que possua registros de log não poderá ser apagada fisicamente com `DELETE`. Isso reforça a boa prática de **exclusão lógica / mudança de estado** (`status = 'CANCELADA'`), preservando toda a rastreabilidade acadêmica e administrativa.

---

## 3. Relacionamentos e Cardinalidades

| Origem | Destino | Cardinalidade | Regra de Deleção (`ON DELETE`) | Explicação |
| :--- | :--- | :--- | :--- | :--- |
| `usuario` | `reserva` | **1 : N** | `RESTRICT` | Um usuário pode possuir várias reservas; cada reserva pertence a exatamente um usuário. Não se apaga um usuário com reservas registradas. |
| `sala` | `reserva` | **1 : N** | `RESTRICT` | Uma sala pode ter várias reservas ao longo do tempo; cada reserva refere-se a exatamente uma sala. |
| `sala` | `recurso` (via `sala_recurso`) | **N : M** | `CASCADE` (de `sala`) / `RESTRICT` (de `recurso`) | Uma sala possui vários recursos e um recurso pode estar em várias salas. |
| `reserva` | `log_reserva` | **1 : N** | `RESTRICT` | Uma reserva pode gerar vários eventos de log (criação, alteração, cancelamento); cada linha de log pertence a uma reserva. |
| `usuario` | `log_reserva` | **1 : N** (opcional) | `SET NULL` | Um usuário pode ser associado a vários logs de operação; caso o usuário seja removido, o log permanece com `usuario_id = NULL`. |

---

## 4. Justificativa da Tabela Intermediária `sala_recurso`

No modelo conceitual (DER), existe um relacionamento **muitos-para-muitos (N:M)** entre `sala` e `recurso`:
- Uma sala pode possuir diversos recursos (ex.: 20 computadores, 1 projetor, 2 condicionadores de ar).
- Um mesmo tipo de recurso (ex.: "Projetor") pode existir em várias salas diferentes.

No modelo relacional, relacionamentos N:M **não podem** ser representados diretamente por uma única chave estrangeira, pois isso violaria a Primeira Forma Normal (geraria colunas repetitivas como `recurso_1, recurso_2` ou listas em um único campo).

A tabela `sala_recurso` resolve esse problema ao:
1. **Decompor o relacionamento N:M** em dois relacionamentos `1:N` (`sala -> sala_recurso` e `recurso -> sala_recurso`).
2. **Acomodar o atributo do relacionamento (`quantidade`)**: a quantidade de projetores ou computadores não pertence apenas à sala nem apenas ao recurso isolado, mas sim à **associação específica entre aquela sala e aquele recurso**.
3. **Garantir unicidade do par `(sala_id, recurso_id)`** por meio da chave primária composta.

---

## 5. Normalização até a 3ª Forma Normal (3FN)

O esquema atual foi projetado respeitando as três primeiras formas normais:

### Primeira Forma Normal (1FN)
- **Regra:** Todos os atributos devem conter apenas valores **atômicos** (indivisíveis), sem grupos repetitivos ou atributos multivalorados, e cada tabela deve ter uma chave primária definida.
- **Aplicação no projeto:**
  - Todas as seis tabelas possuem `PRIMARY KEY` explícita.
  - Recursos de uma sala não são armazenados em uma lista de texto dentro de `sala`, mas sim em linhas individuais de `sala_recurso`.
  - Cada reserva representa um único evento temporal em `reserva`.
  - *(Observação didática sobre `log_reserva`)*: os campos `dados_antigos` e `dados_novos` usam `JSONB` propositalmente por se tratar de uma tabela de **auditoria histórica semiestruturada** (snapshot de log), e não de dados transacionais principais.

### Segunda Forma Normal (2FN)
- **Regra:** A tabela já deve estar na 1FN e **nenhum atributo não-chave pode depender parcialmente** de uma chave primária composta (dependência funcional total).
- **Aplicação no projeto:**
  - As tabelas `usuario`, `sala`, `recurso`, `reserva` e `log_reserva` possuem chave primária simples (`SERIAL`), portanto qualquer atributo não-chave depende integralmente da chave inteira.
  - A única tabela com chave primária composta é `sala_recurso (sala_id, recurso_id)`. Seu único atributo não-chave é `quantidade`, que depende da combinação completa `(sala_id, recurso_id)` (a quantidade de *um recurso específico* dentro de *uma sala específica*), e não apenas da sala ou apenas do recurso.

### Terceira Forma Normal (3FN)
- **Regra:** A tabela já deve estar na 2FN e **não deve haver dependências transitivas** (um atributo não-chave dependendo de outro atributo não-chave).
- **Aplicação no projeto:**
  - Em `reserva`, não armazenamos `nome_usuario`, `email_usuario`, `nome_sala` ou `capacidade_sala`; guardamos apenas `usuario_id` e `sala_id` como chaves estrangeiras. Se armazenássemos `nome_sala` em `reserva`, ele dependeria de `sala_id` (não-chave), gerando redundância e risco de anomalia de atualização.
  - Em `sala_recurso`, não repetimos o `nome` ou a `descricao` do recurso; esses dados ficam isolados na tabela `recurso`.
  - Em `reserva`, a coluna `periodo` é uma **coluna gerada (`GENERATED ALWAYS AS ... STORED`)** calculada deterministicamente a partir de `inicio` e `fim` pelo próprio PostgreSQL. Como ela não é editável manualmente, não há risco de inconsistência ou anomalia de atualização entre `inicio`, `fim` e `periodo`.
