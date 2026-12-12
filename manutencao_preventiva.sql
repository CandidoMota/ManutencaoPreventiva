-- =========================================================
-- Base de Dados: Sistema de Manutenção Preventiva e Corretiva
-- SGBD: PostgreSQL
-- =========================================================

-- =========================================================
-- 1. ENUMERAÇÕES (Tipos fixos do Diagrama de Classes)
-- =========================================================

CREATE TYPE perfil_utilizador_enum AS ENUM (
    'GESTOR',
    'TECNICO'
);

CREATE TYPE especialidade_enum AS ENUM (
    'ELETRICA',
    'MECANICA',
    'AUTOMACAO',
    'HIDRAULICA_PNEUMATICA',
    'GERAL'
);

CREATE TYPE periodicidade_enum AS ENUM (
    'MENSAL',
    'TRIMESTRAL',
    'ANUAL'
);

CREATE TYPE estado_ordem_preventiva_enum AS ENUM (
    'AGENDADA',
    'EM_CURSO',
    'EM_ATRASO',
    'CONCLUIDA'
);

CREATE TYPE estado_ordem_corretiva_enum AS ENUM (
    'AGUARDANDO_TECNICO',
    'EM_CURSO',
    'CONCLUIDA'
);

-- =========================================================
-- 2. MÓDULO 1: UTILIZADORES E DISPONIBILIDADE
-- =========================================================

CREATE TABLE utilizador (
    id SERIAL PRIMARY KEY,
    nome_utilizador VARCHAR(100) UNIQUE NOT NULL,
    palavra_passe VARCHAR(255) NOT NULL,
    perfil perfil_utilizador_enum NOT NULL,
    especialidade especialidade_enum NOT NULL
);

CREATE TABLE indisponibilidade (
    id SERIAL PRIMARY KEY,
    tecnico_id INT NOT NULL REFERENCES utilizador(id) ON DELETE CASCADE,
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    motivo VARCHAR(255),
    CHECK (data_fim >= data_inicio)
);

-- =========================================================
-- 3. MÓDULO 2: EQUIPAMENTOS, TERMINAL E PLANOS PREVENTIVOS
-- =========================================================

CREATE TABLE equipamento (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(50) UNIQUE NOT NULL,
    nome VARCHAR(150) NOT NULL,
    localizacao VARCHAR(150) NOT NULL,
    dados_tecnicos TEXT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE terminal_maquina (
    id SERIAL PRIMARY KEY,
    equipamento_id INT UNIQUE NOT NULL REFERENCES equipamento(id) ON DELETE CASCADE,
    identificador_terminal VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE plano_preventivo (
    id SERIAL PRIMARY KEY,
    equipamento_id INT NOT NULL REFERENCES equipamento(id) ON DELETE CASCADE,
    periodicidade periodicidade_enum NOT NULL,
    especialidade_exigida especialidade_enum NOT NULL
);

CREATE TABLE checklist (
    id SERIAL PRIMARY KEY,
    plano_id INT UNIQUE NOT NULL REFERENCES plano_preventivo(id) ON DELETE CASCADE,
    titulo VARCHAR(150) NOT NULL
);

CREATE TABLE item_checklist (
    id SERIAL PRIMARY KEY,
    checklist_id INT NOT NULL REFERENCES checklist(id) ON DELETE CASCADE,
    descricao TEXT NOT NULL,
    obrigatorio BOOLEAN NOT NULL DEFAULT TRUE
);

-- =========================================================
-- 4. MÓDULO 3: ORDENS DE TRABALHO E EXECUÇÃO
-- =========================================================

CREATE TABLE ordem_trabalho (
    id SERIAL PRIMARY KEY,
    equipamento_id INT NOT NULL REFERENCES equipamento(id) ON DELETE RESTRICT,
    data_criacao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_conclusao TIMESTAMP,
    tecnico_responsavel_fecho_id INT REFERENCES utilizador(id),
    somente_leitura BOOLEAN NOT NULL DEFAULT FALSE
);

-- Relação N:N entre Técnico e Ordem de Trabalho (executantes/escalados)
CREATE TABLE ordem_tecnico (
    ordem_id INT NOT NULL REFERENCES ordem_trabalho(id) ON DELETE CASCADE,
    tecnico_id INT NOT NULL REFERENCES utilizador(id) ON DELETE RESTRICT,
    PRIMARY KEY (ordem_id, tecnico_id)
);

CREATE TABLE ordem_preventiva (
    ordem_id INT PRIMARY KEY REFERENCES ordem_trabalho(id) ON DELETE CASCADE,
    plano_id INT NOT NULL REFERENCES plano_preventivo(id) ON DELETE RESTRICT,
    data_prevista DATE NOT NULL,
    estado estado_ordem_preventiva_enum NOT NULL DEFAULT 'AGENDADA'
);

CREATE TABLE validacao_item_checklist (
    id SERIAL PRIMARY KEY,
    ordem_preventiva_id INT NOT NULL REFERENCES ordem_preventiva(ordem_id) ON DELETE CASCADE,
    item_checklist_id INT NOT NULL REFERENCES item_checklist(id) ON DELETE RESTRICT,
    verificado BOOLEAN NOT NULL DEFAULT FALSE,
    data_validacao TIMESTAMP,
    UNIQUE (ordem_preventiva_id, item_checklist_id)
);

CREATE TABLE ordem_corretiva (
    ordem_id INT PRIMARY KEY REFERENCES ordem_trabalho(id) ON DELETE CASCADE,
    natureza_avaria especialidade_enum NOT NULL,
    estado estado_ordem_corretiva_enum NOT NULL DEFAULT 'AGUARDANDO_TECNICO',
    causa_avaria TEXT,
    procedimento_resolucao TEXT
);

-- =========================================================
-- 5. MÓDULO 4: INVENTÁRIO DE PEÇAS
-- =========================================================

CREATE TABLE peca (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(50) UNIQUE NOT NULL,
    designacao VARCHAR(150) NOT NULL,
    quantidade_stock INT NOT NULL DEFAULT 0 CHECK (quantidade_stock >= 0)
);

CREATE TABLE consumo_peca (
    id SERIAL PRIMARY KEY,
    ordem_id INT NOT NULL REFERENCES ordem_trabalho(id) ON DELETE RESTRICT,
    peca_id INT NOT NULL REFERENCES peca(id) ON DELETE RESTRICT,
    quantidade_utilizada INT NOT NULL CHECK (quantidade_utilizada > 0),
    data_registo TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- 6. MÓDULO 5: NOTIFICAÇÕES E CHAT DE TRIAGEM
-- =========================================================

CREATE TABLE notificacao (
    id SERIAL PRIMARY KEY,
    ordem_id INT NOT NULL REFERENCES ordem_trabalho(id) ON DELETE CASCADE,
    tecnico_id INT NOT NULL REFERENCES utilizador(id) ON DELETE CASCADE,
    mensagem TEXT NOT NULL,
    data_envio TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ativa BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE chat_triagem (
    id SERIAL PRIMARY KEY,
    ordem_corretiva_id INT UNIQUE NOT NULL REFERENCES ordem_corretiva(ordem_id) ON DELETE CASCADE,
    data_abertura TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ativo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE mensagem (
    id SERIAL PRIMARY KEY,
    chat_id INT NOT NULL REFERENCES chat_triagem(id) ON DELETE CASCADE,
    tecnico_id INT NOT NULL REFERENCES utilizador(id) ON DELETE RESTRICT,
    conteudo TEXT NOT NULL,
    data_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- 7. ÍNDICES DE DESEMPENHO (RNF-03)
-- =========================================================

CREATE INDEX idx_ordem_equipamento ON ordem_trabalho(equipamento_id);
CREATE INDEX idx_preventiva_data ON ordem_preventiva(data_prevista);
CREATE INDEX idx_preventiva_estado ON ordem_preventiva(estado);
CREATE INDEX idx_corretiva_estado ON ordem_corretiva(estado);

-- =========================================================
-- 8. IMUTABILIDADE DE ORDENS CONCLUÍDAS (RNF-02 / RN-03)
-- =========================================================

CREATE OR REPLACE FUNCTION bloquear_alteracao_ordem_concluida()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.somente_leitura = TRUE THEN
        RAISE EXCEPTION 'Ordens de trabalho concluídas são imutáveis e não podem ser alteradas ou eliminadas.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_ordem_imutavel
BEFORE UPDATE OR DELETE ON ordem_trabalho
FOR EACH ROW
EXECUTE FUNCTION bloquear_alteracao_ordem_concluida();
