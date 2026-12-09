-- ============================================================================
-- Arquivo: database/04_constraints.sql
-- Projeto: Sistema de Reserva de Salas e Laboratórios (reservas_salas)
-- Objetivo: Aplicar restrições avançadas após a criação das tabelas.
-- Estado: JÁ EXECUTADO no banco de dados local.
-- ============================================================================

-- Garante que não existam duas reservas com status 'ATIVA' na mesma sala
-- cujos períodos se sobreponham.
-- Como o intervalo 'periodo' usa limite '[)' (fechado no início e aberto
-- no fim), reservas consecutivas (ex.: 10h-11h e 11h-12h) são permitidas.
ALTER TABLE reserva
ADD CONSTRAINT reserva_sem_sobreposicao
EXCLUDE USING gist (
    sala_id WITH =,
    periodo WITH &&
)
WHERE (status = 'ATIVA');
