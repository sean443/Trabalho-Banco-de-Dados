# Glossário Técnico — Conceitos Aplicados no Projeto

Este glossário explica, em linguagem acessível e aplicada ao projeto `reservas_salas`, os principais termos e recursos de Banco de Dados utilizados até o momento.

---

### PK (Primary Key / Chave Primária)
Identificador único de cada linha (registro) em uma tabela. Não pode ser nulo (`NOT NULL`) nem repetido.
- **No projeto:** `usuario_id` em `usuario`, `sala_id` em `sala` e a chave composta `(sala_id, recurso_id)` em `sala_recurso`.

### FK (Foreign Key / Chave Estrangeira)
Coluna (ou conjunto de colunas) que referencia a chave primária de outra tabela, garantindo **integridade referencial** (não é possível criar uma reserva para uma sala que não existe).
- **No projeto:** `reserva.usuario_id` referencia `usuario(usuario_id)` e `reserva.sala_id` referencia `sala(sala_id)`.
- **Políticas `ON DELETE` usadas:**
  - `RESTRICT`: impede excluir o registro pai se houver filhos vinculados (ex.: não apaga `sala` com `reserva`).
  - `CASCADE`: ao excluir o pai, exclui os vínculos dependentes automaticamente (ex.: ao excluir uma `sala`, remove seus registros em `sala_recurso`).
  - `SET NULL`: ao excluir o pai, define a FK como `NULL` no registro filho (ex.: em `log_reserva.usuario_id`, preservando o histórico de auditoria).

### UNIQUE
Restrição que impede valores duplicados em uma coluna ou conjunto de colunas.
- **No projeto:** `usuario.email`, `usuario.matricula`, `sala.nome` e `recurso.nome`.

### NOT NULL
Restrição que proíbe valores ausentes (nulos) em uma coluna, obrigando o preenchimento do dado.
- **No projeto:** `nome`, `email` e `matricula` em `usuario`; `inicio`, `fim` e `quantidade_pessoas` em `reserva`.

### CHECK
Restrição que valida uma condição lógica antes de aceitar um `INSERT` ou `UPDATE`.
- **No projeto:**
  - `CHECK (capacidade > 0)` em `sala`.
  - `CHECK (quantidade > 0)` em `sala_recurso`.
  - `CHECK (quantidade_pessoas > 0)` e `CHECK (fim > inicio)` em `reserva`.

### ENUM (Enumerated Type)
Tipo de dado personalizado composto por uma lista fixa e pré-definida de valores válidos. O banco rejeita qualquer valor fora da lista.
- **No projeto:** `status_reserva` com os valores `'ATIVA'`, `'CANCELADA'` e `'CONCLUIDA'`.

### SERIAL
Atalho do PostgreSQL para criar uma coluna inteira com preenchimento automático sequencial (atrelada a uma `SEQUENCE`), muito usada para chaves primárias artificiais (surrogate keys).
- **No projeto:** `usuario_id`, `sala_id`, `recurso_id`, `reserva_id` e `log_id`.

### TIMESTAMPTZ (Timestamp With Time Zone)
Tipo de data e hora com suporte a fuso horário. Internamente, o PostgreSQL armazena o instante em UTC e converte na leitura conforme o fuso configurado na sessão, evitando erros em horários de verão ou acessos de fusos diferentes.
- **No projeto:** `reserva.inicio`, `reserva.fim`, `reserva.criada_em` e `log_reserva.data_operacao`.

### TSTZRANGE (Timestamp With Time Zone Range)
Tipo nativo do PostgreSQL que representa um **intervalo contínuo** entre duas datas/horas (`TIMESTAMPTZ`), permitindo operações nativas como verificar sobreposição (`&&`), contenção (`@>`) e interseção.
- **No projeto:** a coluna `reserva.periodo` é gerada automaticamente pela expressão `tstzrange(inicio, fim, '[)')`.
  - O colchete `[` indica limite **fechado** (inclui o instante `inicio`).
  - O parêntese `)` indica limite **aberto** (exclui o instante exato `fim`), permitindo que uma reserva termine às `10:00` e outra comece às `10:00` sem conflito.

### GENERATED ALWAYS AS (...) STORED
Recurso do PostgreSQL para **colunas geradas armazenadas**: o valor é calculado automaticamente a partir de outras colunas da mesma linha e salvo fisicamente em disco, podendo ser indexado (como no índice GiST de `periodo`).

### GiST (Generalized Search Tree) e extensão `btree_gist`
`GiST` é uma estrutura de índice avançada do PostgreSQL projetada para tipos complexos, como intervalos (`TSTZRANGE`) e dados geométricos.
Como um índice `GiST` padrão não sabe indexar igualdade (`=`) para tipos escalares simples como `INTEGER` (`sala_id`), habilitamos a extensão `btree_gist` em [01_extensions.sql](../database/01_extensions.sql) para combinar `sala_id WITH =` e `periodo WITH &&` no mesmo índice.

### EXCLUDE (Exclusion Constraint / Restrição de Exclusão)
Restrição que garante que, para quaisquer duas linhas da tabela que atendam à condição, **não** podem satisfazer simultaneamente todos os operadores especificados.
- **No projeto (`reserva_sem_sobreposicao`):**
  ```sql
  EXCLUDE USING gist (
      sala_id WITH =,
      periodo WITH &&
  )
  WHERE (status = 'ATIVA')
  ```
  Tradução prática: *"não podem existir duas linhas com `status = 'ATIVA'` que tenham a **mesma sala (`=`)** E **intervalos que se sobrepõem (`&&`)** ao mesmo tempo"*.

### JSONB (Binary JSON)
Formato binário otimizado do PostgreSQL para armazenar dados JSON estruturados. Diferente do tipo `JSON` em texto puro, o `JSONB` valida a estrutura, remove espaços extras e permite indexação e consultas rápidas dentro das chaves.
- **No projeto:** `log_reserva.dados_antigos` e `log_reserva.dados_novos` armazenarão os retratos (snapshots) dos registros antes e depois de cada operação auditada.

### 3FN (Terceira Forma Normal)
Nível clássico de normalização de bancos relacionais que elimina redundâncias e anomalias de inserção, atualização e remoção:
1. **1FN:** valores atômicos e chave primária definida (sem listas ou grupos repetitivos).
2. **2FN:** estar na 1FN e nenhum atributo não-chave depender apenas de parte de uma chave composta.
3. **3FN:** estar na 2FN e nenhum atributo não-chave depender transitivamente de outro atributo não-chave.
- **No projeto:** os dados do usuário e da sala ficam em suas próprias tabelas, ligados à `reserva` apenas por `usuario_id` e `sala_id`, e o relacionamento N:M entre salas e recursos é isolado em `sala_recurso`.
