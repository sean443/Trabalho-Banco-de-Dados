# Registro e Planejamento de Testes

Este documento define o formato padrão para planejar, executar e comprovar os testes do **Sistema de Reserva de Salas e Laboratórios**.

> **Estado atual:** Nenhum teste foi executado até o momento neste repositório. Os cenários abaixo representam o roteiro inicial planejado para quando as funções, triggers e aplicação CLI forem implementados.

---

## 1. Modelo de Registro de Testes

Cada teste executado futuramente deverá ser documentado com os seguintes campos:

| ID | Categoria | Descrição do Cenário | Pré-condição | Resultado Esperado | Resultado Obtido | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| *Ex.: T-01* | *Integridade* | *...* | *...* | *...* | *A preencher após execução* | *Pendente* |

---

## 2. Cenários Planejados (Ainda Não Executados)

### 2.1. Integridade e Restrições do Banco
| ID | Descrição do Cenário | Resultado Esperado | Resultado Obtido | Status |
| :--- | :--- | :--- | :--- | :--- |
| `T-01` | Criar reserva válida para sala ativa e dentro da capacidade. | Reserva inserida com `status = 'ATIVA'` e `periodo` gerado automaticamente. | *Não executado* | Pendente |
| `T-02` | Tentar criar duas reservas `'ATIVA'` com horários sobrepostos na mesma sala. | Banco rejeita a segunda inserção por violação da constraint `reserva_sem_sobreposicao`. | *Não executado* | Pendente |
| `T-03` | Criar duas reservas consecutivas na mesma sala (ex.: 10h-11h e 11h-12h). | Ambas aceitas, pois `tstzrange` usa intervalo `[)`. | *Não executado* | Pendente |
| `T-04` | Cancelar uma reserva (`status = 'CANCELADA'`) e reservar o mesmo horário novamente. | Nova reserva aceita, pois a constraint parcial filtra `WHERE (status = 'ATIVA')`. | *Não executado* | Pendente |
| `T-05` | Tentar criar reserva com `fim <= inicio` ou `quantidade_pessoas <= 0`. | Banco rejeita por violação de `CHECK`. | *Não executado* | Pendente |

### 2.2. Regras Futuras (Triggers, Funções e CLI)
| ID | Descrição do Cenário | Resultado Esperado | Resultado Obtido | Status |
| :--- | :--- | :--- | :--- | :--- |
| `T-06` | Verificar gravação automática em `log_reserva` ao criar/cancelar reserva. | Registro criado com `operacao`, `dados_antigos` e `dados_novos` em `JSONB`. | *Não executado* | Pendente |
| `T-07` | Tentar reservar sala com `ativa = FALSE` ou acima de `sala.capacidade`. | Operação bloqueada pela regra de negócio no banco. | *Não executado* | Pendente |
| `T-08` | Medir tempo de execução das 5 consultas analíticas com massa de 10.000+ reservas antes e depois de `08_indexes.sql`. | Redução mensurável de custo/tempo no `EXPLAIN ANALYZE`. | *Não executado* | Pendente |

---

## 3. Evidências de Execução

*(Seção reservada para colar futuramente saídas reais de terminal, capturas de `EXPLAIN ANALYZE` e logs do PostgreSQL após cada bateria de testes.)*
