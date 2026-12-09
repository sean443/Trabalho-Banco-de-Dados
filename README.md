# Sistema de Reserva de Salas e Laboratórios

Projeto acadêmico da disciplina de Banco de Dados voltado ao controle completo de reservas de salas e laboratórios utilizando **PostgreSQL 18** e **Python com SQL puro** (sem ORM).

---

## 1. Objetivo do Projeto

Desenvolver um sistema robusto, auditável e performático para gerenciar o agendamento de salas e laboratórios institucionais. O projeto prioriza o uso de recursos nativos do SGBD relacional — como integridade referencial, tipos específicos de intervalo (`TSTZRANGE`), restrição de exclusão (`EXCLUDE USING gist`), triggers de auditoria, funções armazenadas, visões analíticas e controle de permissões — integrados a uma aplicação Python em linha de comando (CLI).

---

## 2. Tecnologias Utilizadas

- **Banco de Dados:** PostgreSQL 18 (banco local `reservas_salas`)
- **Extensão:** `btree_gist`
- **Linguagem da Aplicação:** Python
- **Driver de Acesso ao Banco:** `psycopg` (versão 3), utilizando **SQL puro (sem ORM)**
- **Versionamento:** Git e GitHub
- **Ambiente de Desenvolvimento:** Visual Studio Code (VS Code)

---

## 3. Estrutura de Pastas

```text
Trabalho BD/
├── database/
│   ├── 01_extensions.sql      # Extensões do PostgreSQL (btree_gist) [EXECUTADO]
│   ├── 02_types.sql           # Tipos personalizados ENUM [EXECUTADO]
│   ├── 03_tables.sql          # Definição das 6 tabelas do sistema [EXECUTADO]
│   ├── 04_constraints.sql     # Restrição de não sobreposição (GiST) [EXECUTADO]
│   ├── 05_functions.sql       # Funções de reserva, cancelamento e ocupação [PENDENTE]
│   ├── 06_triggers.sql        # Triggers de auditoria e regras de negócio [PENDENTE]
│   ├── 07_views.sql           # Views e Materialized View de ocupação [PENDENTE]
│   ├── 08_indexes.sql         # Índices adicionais para otimização [PENDENTE]
│   ├── 09_seed.sql            # Dados iniciais e carga de 10.000+ reservas [PENDENTE]
│   ├── 10_analytics.sql       # Cinco consultas analíticas [PENDENTE]
│   └── 11_permissions.sql     # Roles e permissões da aplicação [PENDENTE]
│
├── app/
│   ├── main.py                # Interface de linha de comando (CLI) [PENDENTE]
│   ├── database.py            # Conexão com PostgreSQL via psycopg 3 [PENDENTE]
│   ├── reservations.py        # Operações de criação e cancelamento [PENDENTE]
│   └── reports.py             # Consultas e relatórios [PENDENTE]
│
├── docs/
│   ├── modelagem.md           # Tabelas, chaves, cardinalidades e 3FN
│   ├── requisitos.md          # Controle de requisitos implementados e pendentes
│   ├── arquitetura.md         # Divisão entre banco, aplicação e CLI
│   ├── glossario.md           # Conceitos técnicos utilizados no projeto
│   └── testes.md              # Modelo para registro futuro de testes
│
├── README.md                  # Visão geral e guia do projeto
├── requirements.txt           # Dependência Python (psycopg 3)
└── .gitignore                 # Regras de arquivos ignorados pelo Git
```

---

## 4. Como o Projeto Será Desenvolvido

O desenvolvimento seguirá uma abordagem incremental em camadas:

1. **Estrutura física e integridade básica (concluída):** criação das extensões, tipos, tabelas normalizadas e restrição contra conflito de horários diretamente no PostgreSQL.
2. **Lógica programável no banco (próxima etapa):** implementação de funções (`05_functions.sql`) e triggers (`06_triggers.sql`) para encapsular regras de negócio e auditoria automática em `log_reserva`.
3. **Camada de consulta e desempenho:** criação de views/materialized views (`07_views.sql`), massa de dados realista com 10.000+ reservas (`09_seed.sql`), consultas analíticas (`10_analytics.sql`) e índices otimizados (`08_indexes.sql`).
4. **Segurança:** definição de roles e permissões (`11_permissions.sql`) com princípio do menor privilégio.
5. **Aplicação Python CLI:** conexão via `psycopg` 3 (`app/database.py`), operações de reserva (`app/reservations.py`), relatórios (`app/reports.py`) e menu CLI (`app/main.py`).
6. **Validação e testes:** execução dos cenários descritos em `docs/testes.md` e registro dos resultados reais obtidos.

---

## 5. Estado Atual da Implementação

### Já implementado no banco `reservas_salas` e documentado nos scripts `01` a `04`:
- Extensão `btree_gist` habilitada.
- Tipo ENUM `status_reserva` (`'ATIVA'`, `'CANCELADA'`, `'CONCLUIDA'`).
- Seis tabelas criadas: `usuario`, `sala`, `recurso`, `sala_recurso`, `reserva` e `log_reserva`.
- Restrição de exclusão `reserva_sem_sobreposicao` (`EXCLUDE USING gist`) impedindo reservas `'ATIVA'` sobrepostas na mesma sala.

### Apenas estruturado (ainda não implementado):
- Scripts SQL `05_functions.sql` até `11_permissions.sql` (contêm somente comentários descritivos).
- Módulos Python em `app/` (contêm somente docstrings de responsabilidade).
- Registro de execução de testes em `docs/testes.md` (aguardando implementação e execução).

---

## 6. Como Futuramente Executar a Aplicação

> **Atenção:** Os módulos Python em `app/` ainda não foram implementados e as dependências ainda não foram instaladas. Os passos abaixo descrevem como o projeto será executado quando essas etapas forem concluídas.

1. **Preparar o ambiente virtual Python (no PowerShell, na raiz do projeto):**
   ```powershell
   python -m venv .venv
   .\.venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   ```
2. **Configurar variáveis de ambiente:**
   - Criar um arquivo `.env` (ignorado pelo Git) com host, porta, nome do banco (`reservas_salas`), usuário e senha.
3. **Garantir que todos os scripts SQL (`01` a `11`) tenham sido aplicados na ordem numérica no banco `reservas_salas`.**
4. **Executar a interface CLI:**
   ```powershell
   python -m app.main
   ```
