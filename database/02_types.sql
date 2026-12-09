-- ============================================================================
-- Arquivo: database/02_types.sql
-- Projeto: Sistema de Reserva de Salas e Laboratórios (reservas_salas)
-- Objetivo: Definir tipos personalizados (ENUM) utilizados pelas tabelas.
-- Estado: JÁ EXECUTADO no banco de dados local.
-- ============================================================================

-- Define os estados possíveis de uma reserva no ciclo de vida do sistema:
--   'ATIVA'     : reserva válida e vigente (bloqueia o horário na sala)
--   'CANCELADA' : reserva cancelada (libera o horário para novas reservas)
--   'CONCLUIDA' : reserva cujo período já foi finalizado
CREATE TYPE status_reserva AS ENUM (
    'ATIVA',
    'CANCELADA',
    'CONCLUIDA'
);
