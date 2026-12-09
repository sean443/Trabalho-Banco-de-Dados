-- ============================================================================
-- Arquivo: database/01_extensions.sql
-- Projeto: Sistema de Reserva de Salas e Laboratórios (reservas_salas)
-- Objetivo: Habilitar extensões necessárias no PostgreSQL 18.
-- Estado: JÁ EXECUTADO no banco de dados local.
-- ============================================================================

-- A extensão btree_gist permite usar tipos escalares (como INTEGER em sala_id)
-- dentro de índices GiST. Isso é obrigatório para combinar igualdade (=)
-- com sobreposição de intervalos (&&) na restrição EXCLUDE da tabela reserva.
CREATE EXTENSION IF NOT EXISTS btree_gist;
