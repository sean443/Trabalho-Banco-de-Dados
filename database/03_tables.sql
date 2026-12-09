-- ============================================================================
-- Arquivo: database/03_tables.sql
-- Projeto: Sistema de Reserva de Salas e Laboratórios (reservas_salas)
-- Objetivo: Criar as tabelas base do modelo relacional normalizado.
-- Estado: JÁ EXECUTADO no banco de dados local.
-- Ordem de criação: tabelas independentes primeiro, depois associativas
-- e dependentes, respeitando as referências de chave estrangeira (FK).
-- ============================================================================

-- 1. Tabela de usuários que podem realizar reservas
CREATE TABLE usuario (
    usuario_id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    matricula VARCHAR(30) NOT NULL UNIQUE,
    tipo_usuario VARCHAR(30) NOT NULL
);

-- 2. Tabela de salas e laboratórios disponíveis para reserva
CREATE TABLE sala (
    sala_id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    capacidade INTEGER NOT NULL CHECK (capacidade > 0),
    tipo VARCHAR(50) NOT NULL,
    localizacao VARCHAR(100),
    ativa BOOLEAN NOT NULL DEFAULT TRUE
);

-- 3. Tabela de recursos/equipamentos que podem compor uma sala
CREATE TABLE recurso (
    recurso_id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT
);

-- 4. Tabela associativa (N:N) entre sala e recurso, armazenando quantidade
CREATE TABLE sala_recurso (
    sala_id INTEGER NOT NULL,
    recurso_id INTEGER NOT NULL,
    quantidade INTEGER NOT NULL DEFAULT 1 CHECK (quantidade > 0),
    PRIMARY KEY (sala_id, recurso_id),
    FOREIGN KEY (sala_id) REFERENCES sala(sala_id) ON DELETE CASCADE,
    FOREIGN KEY (recurso_id) REFERENCES recurso(recurso_id) ON DELETE RESTRICT
);

-- 5. Tabela principal de reservas de salas/laboratórios
CREATE TABLE reserva (
    reserva_id SERIAL PRIMARY KEY,
    usuario_id INTEGER NOT NULL REFERENCES usuario(usuario_id) ON DELETE RESTRICT,
    sala_id INTEGER NOT NULL REFERENCES sala(sala_id) ON DELETE RESTRICT,
    inicio TIMESTAMPTZ NOT NULL,
    fim TIMESTAMPTZ NOT NULL,
    periodo TSTZRANGE GENERATED ALWAYS AS (tstzrange(inicio, fim, '[)')) STORED,
    status status_reserva NOT NULL DEFAULT 'ATIVA',
    quantidade_pessoas INTEGER NOT NULL CHECK (quantidade_pessoas > 0),
    criada_em TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (fim > inicio)
);

-- 6. Tabela de auditoria/histórico das operações realizadas sobre reservas
CREATE TABLE log_reserva (
    log_id SERIAL PRIMARY KEY,
    reserva_id INTEGER NOT NULL REFERENCES reserva(reserva_id) ON DELETE RESTRICT,
    usuario_id INTEGER REFERENCES usuario(usuario_id) ON DELETE SET NULL,
    operacao VARCHAR(30) NOT NULL,
    dados_antigos JSONB,
    dados_novos JSONB,
    data_operacao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
