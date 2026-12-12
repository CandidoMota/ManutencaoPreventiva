-- =========================================================
-- Script de Testes Completos: Manutenção Preventiva e Corretiva
-- SGBD: PostgreSQL (para executar no pgAdmin 4)
-- =========================================================
-- COMO USAR:
-- 1. Abra este ficheiro na Query Tool da base de dados "manutencao_preventiva".
-- 2. Carregue em F5 (Execute) para correr todos os testes de uma só vez.
-- 3. Veja os resultados dos testes no separador "Messages" (Mensagens)
--    e a tabela final no separador "Data Output".
-- =========================================================

-- (Opcional) Descomente a linha abaixo se quiser limpar os dados antes de repetir os testes:
-- TRUNCATE TABLE mensagem, chat_triagem, notificacao, consumo_peca, peca, validacao_item_checklist, ordem_corretiva, ordem_preventiva, ordem_tecnico, ordem_trabalho, item_checklist, checklist, plano_preventivo, terminal_maquina, equipamento, indisponibilidade, utilizador RESTART IDENTITY CASCADE;

-- =========================================================
-- PARTE 1: TESTES POSITIVOS (Inserção de Dados e Fluxos Normais)
-- =========================================================

-- 1.1 Inserir Utilizadores (Módulo 1 - RNF-01 / UC-07)
INSERT INTO utilizador (nome_utilizador, palavra_passe, perfil, especialidade) VALUES
('carlos.gestor', 'hash_segura_gestor', 'GESTOR', 'GERAL'),
('ana.eletrica', 'hash_segura_ana', 'TECNICO', 'ELETRICA'),
('joao.mecanica', 'hash_segura_joao', 'TECNICO', 'MECANICA');

-- 1.2 Inserir Férias / Indisponibilidade válida (Módulo 1 - RF-11 / UC-10)
INSERT INTO indisponibilidade (tecnico_id, data_inicio, data_fim, motivo)
VALUES (
    (SELECT id FROM utilizador WHERE nome_utilizador = 'joao.mecanica'),
    '2026-08-01',
    '2026-08-15',
    'Férias de verão'
);

-- 1.3 Inserir Equipamentos e Terminal Quiosque (Módulo 2 - RF-01 / RF-07 / UC-08)
INSERT INTO equipamento (codigo, nome, localizacao, dados_tecnicos) VALUES
('PRENSA-01', 'Prensa Hidráulica 200T', 'Linha A - Setor 1', 'Pressão máx: 200 bar; Motor: 15kW'),
('TORNO-02', 'Torno CNC XYZ', 'Linha B - Setor 2', 'Potência: 22kW; Tensão: 400V');

INSERT INTO terminal_maquina (equipamento_id, identificador_terminal)
VALUES (
    (SELECT id FROM equipamento WHERE codigo = 'PRENSA-01'),
    'TERM-PRENSA-01'
);

-- 1.4 Inserir Plano Preventivo, Checklist e Itens (Módulo 2 - RF-02 / UC-05)
INSERT INTO plano_preventivo (equipamento_id, periodicidade, especialidade_exigida)
VALUES (
    (SELECT id FROM equipamento WHERE codigo = 'PRENSA-01'),
    'MENSAL',
    'MECANICA'
);

INSERT INTO checklist (plano_id, titulo)
VALUES (
    (SELECT id FROM plano_preventivo LIMIT 1),
    'Checklist Mensal - Prensa Hidráulica'
);

INSERT INTO item_checklist (checklist_id, descricao, obrigatorio) VALUES
((SELECT id FROM checklist LIMIT 1), 'Verificar nível e pressão do óleo hidráulico', TRUE),
((SELECT id FROM checklist LIMIT 1), 'Inspecionar correias e rolamentos', TRUE),
((SELECT id FROM checklist LIMIT 1), 'Limpeza exterior do painel', FALSE);

-- 1.5 Inserir Peças no Inventário (Módulo 4 - RF-12 / UC-11)
INSERT INTO peca (codigo, designacao, quantidade_stock) VALUES
('ROL-001', 'Rolamento SKF 6205', 10),
('FUS-002', 'Fusível Industrial 32A', 5);

-- 1.6 Fluxo Completo de Ordem Preventiva (Módulo 3 e 4 - RF-03, RF-06, RF-12, UC-02)
DO $$
DECLARE
    v_ordem_id INT;
    v_tecnico_id INT;
    v_plano_id INT;
    v_equip_id INT;
    v_peca_id INT;
BEGIN
    SELECT id INTO v_tecnico_id FROM utilizador WHERE nome_utilizador = 'joao.mecanica';
    SELECT id INTO v_equip_id FROM equipamento WHERE codigo = 'PRENSA-01';
    SELECT id INTO v_plano_id FROM plano_preventivo WHERE equipamento_id = v_equip_id LIMIT 1;
    SELECT id INTO v_peca_id FROM peca WHERE codigo = 'ROL-001';

    -- Criar Ordem de Trabalho base
    INSERT INTO ordem_trabalho (equipamento_id)
    VALUES (v_equip_id)
    RETURNING id INTO v_ordem_id;

    -- Escalar técnico
    INSERT INTO ordem_tecnico (ordem_id, tecnico_id) VALUES (v_ordem_id, v_tecnico_id);

    -- Criar Ordem Preventiva
    INSERT INTO ordem_preventiva (ordem_id, plano_id, data_prevista, estado)
    VALUES (v_ordem_id, v_plano_id, CURRENT_DATE, 'AGENDADA');

    -- Emitir notificação persistente (Módulo 5 - RF-05 / UC-01)
    INSERT INTO notificacao (ordem_id, tecnico_id, mensagem)
    VALUES (v_ordem_id, v_tecnico_id, 'Manutenção preventiva MENSAL agendada para PRENSA-01.');

    -- Validar todos os itens obrigatórios do checklist
    INSERT INTO validacao_item_checklist (ordem_preventiva_id, item_checklist_id, verificado, data_validacao)
    SELECT v_ordem_id, id, TRUE, NOW()
    FROM item_checklist
    WHERE checklist_id = (SELECT id FROM checklist WHERE plano_id = v_plano_id);

    -- Registar consumo de 2 rolamentos e abater ao stock (10 -> 8)
    INSERT INTO consumo_peca (ordem_id, peca_id, quantidade_utilizada)
    VALUES (v_ordem_id, v_peca_id, 2);

    UPDATE peca SET quantidade_stock = quantidade_stock - 2 WHERE id = v_peca_id;

    -- Concluir Ordem Preventiva e bloquear alterações (RNF-02 / RN-03)
    UPDATE ordem_preventiva SET estado = 'CONCLUIDA' WHERE ordem_id = v_ordem_id;
    UPDATE notificacao SET ativa = FALSE WHERE ordem_id = v_ordem_id;
    UPDATE ordem_trabalho
    SET data_conclusao = NOW(),
        tecnico_responsavel_fecho_id = v_tecnico_id,
        somente_leitura = TRUE
    WHERE id = v_ordem_id;

    RAISE NOTICE 'PASSOU [1.6]: Fluxo completo de Ordem Preventiva e abate de stock concluído.';
END $$;

-- 1.7 Fluxo de Ordem Corretiva e Chat de Triagem (Módulo 3 e 5 - RF-07, RF-08, RF-09, RF-10)
DO $$
DECLARE
    v_ordem_corr_id INT;
    v_tecnico_id INT;
    v_equip_id INT;
    v_chat_id INT;
BEGIN
    SELECT id INTO v_tecnico_id FROM utilizador WHERE nome_utilizador = 'ana.eletrica';
    SELECT id INTO v_equip_id FROM equipamento WHERE codigo = 'TORNO-02';

    -- Reporte de avaria no Terminal da Máquina
    INSERT INTO ordem_trabalho (equipamento_id)
    VALUES (v_equip_id)
    RETURNING id INTO v_ordem_corr_id;

    INSERT INTO ordem_corretiva (ordem_id, natureza_avaria, estado)
    VALUES (v_ordem_corr_id, 'ELETRICA', 'AGUARDANDO_TECNICO');

    -- Notificação prioritária
    INSERT INTO notificacao (ordem_id, tecnico_id, mensagem)
    VALUES (v_ordem_corr_id, v_tecnico_id, 'Avaria ELETRICA reportada em TORNO-02.');

    -- Simular abertura de Chat de Triagem (caso todos ocupados)
    INSERT INTO chat_triagem (ordem_corretiva_id)
    VALUES (v_ordem_corr_id)
    RETURNING id INTO v_chat_id;

    INSERT INTO mensagem (chat_id, tecnico_id, conteudo)
    VALUES (v_chat_id, v_tecnico_id, 'Vou assumir esta avaria no Torno 02 assim que fechar a inspeção.');

    -- Técnico aceita e conclui a corretiva
    INSERT INTO ordem_tecnico (ordem_id, tecnico_id) VALUES (v_ordem_corr_id, v_tecnico_id);
    UPDATE ordem_corretiva
    SET estado = 'CONCLUIDA',
        causa_avaria = 'Fusível principal queimado por pico de tensão',
        procedimento_resolucao = 'Substituição do fusível de 32A e teste de isolamento'
    WHERE ordem_id = v_ordem_corr_id;

    UPDATE notificacao SET ativa = FALSE WHERE ordem_id = v_ordem_corr_id;
    UPDATE chat_triagem SET ativo = FALSE WHERE id = v_chat_id;

    UPDATE ordem_trabalho
    SET data_conclusao = NOW(),
        tecnico_responsavel_fecho_id = v_tecnico_id,
        somente_leitura = TRUE
    WHERE id = v_ordem_corr_id;

    RAISE NOTICE 'PASSOU [1.7]: Fluxo completo de Ordem Corretiva, Notificação e Chat de Triagem concluído.';
END $$;


-- =========================================================
-- PARTE 2: TESTES NEGATIVOS (Validação de Regras e Bloqueios)
-- =========================================================
-- Estes blocos testam se a base de dados BLOQUEIA operações proibidas.
-- Se o bloqueio funcionar corretamente, verá "PASSOU" no separador Messages.

-- 2.1 Teste: Impedir stock negativo (RNF-04 / UC-11)
DO $$
BEGIN
    UPDATE peca SET quantidade_stock = -1 WHERE codigo = 'ROL-001';
    RAISE EXCEPTION 'FALHOU [2.1]: A base de dados permitiu stock negativo!';
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'PASSOU [2.1]: Stock negativo bloqueado corretamente pela restrição CHECK.';
END $$;

-- 2.2 Teste: Impedir consumo de peças igual ou inferior a zero (RF-12)
DO $$
BEGIN
    INSERT INTO consumo_peca (ordem_id, peca_id, quantidade_utilizada)
    VALUES (
        (SELECT id FROM ordem_trabalho LIMIT 1),
        (SELECT id FROM peca WHERE codigo = 'ROL-001'),
        0
    );
    RAISE EXCEPTION 'FALHOU [2.2]: A base de dados permitiu consumo de 0 peças!';
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'PASSOU [2.2]: Consumo de peças <= 0 bloqueado corretamente.';
END $$;

-- 2.3 Teste: Impedir data de fim de férias anterior à data de início (RF-11 / UC-10)
DO $$
BEGIN
    INSERT INTO indisponibilidade (tecnico_id, data_inicio, data_fim, motivo)
    VALUES (
        (SELECT id FROM utilizador WHERE nome_utilizador = 'ana.eletrica'),
        '2026-09-20',
        '2026-09-10',
        'Datas inválidas'
    );
    RAISE EXCEPTION 'FALHOU [2.3]: A base de dados permitiu data_fim < data_inicio!';
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'PASSOU [2.3]: Intervalo de férias inválido bloqueado corretamente.';
END $$;

-- 2.4 Teste: Impedir ordem para equipamento inexistente (RNF-04)
DO $$
BEGIN
    INSERT INTO ordem_trabalho (equipamento_id) VALUES (99999);
    RAISE EXCEPTION 'FALHOU [2.4]: A base de dados permitiu ordem para equipamento inexistente!';
EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'PASSOU [2.4]: Ordem para equipamento inexistente bloqueada pela Foreign Key.';
END $$;

-- 2.5 Teste: Impedir ALTERAÇÃO (UPDATE) de ordem concluída (RNF-02 / RN-03)
DO $$
BEGIN
    UPDATE ordem_trabalho
    SET somente_leitura = FALSE
    WHERE somente_leitura = TRUE;
    RAISE WARNING 'FALHOU [2.5]: O trigger permitiu alterar uma ordem concluída!';
EXCEPTION
    WHEN raise_exception THEN
        IF SQLERRM LIKE '%imutáveis%' THEN
            RAISE NOTICE 'PASSOU [2.5]: Alteração (UPDATE) de ordem concluída bloqueada pelo trigger.';
        ELSE
            RAISE EXCEPTION '%', SQLERRM;
        END IF;
END $$;

-- 2.6 Teste: Impedir ELIMINAÇÃO (DELETE) de ordem concluída (RNF-02 / UC-08)
DO $$
BEGIN
    DELETE FROM ordem_trabalho
    WHERE somente_leitura = TRUE;
    RAISE WARNING 'FALHOU [2.6]: O trigger permitiu eliminar uma ordem concluída!';
EXCEPTION
    WHEN raise_exception THEN
        IF SQLERRM LIKE '%imutáveis%' THEN
            RAISE NOTICE 'PASSOU [2.6]: Eliminação (DELETE) de ordem concluída bloqueada pelo trigger.';
        ELSE
            RAISE EXCEPTION '%', SQLERRM;
        END IF;
END $$;

-- 2.7 Teste: Impedir código de equipamento duplicado (UNIQUE)
DO $$
BEGIN
    INSERT INTO equipamento (codigo, nome, localizacao)
    VALUES ('PRENSA-01', 'Outra Prensa', 'Linha C');
    RAISE EXCEPTION 'FALHOU [2.7]: A base de dados permitiu código de equipamento duplicado!';
EXCEPTION
    WHEN unique_violation THEN
        RAISE NOTICE 'PASSOU [2.7]: Código de equipamento duplicado bloqueado pela restrição UNIQUE.';
END $$;

-- 2.8 Teste: Impedir especialidade fora da enumeração (ENUM)
DO $$
BEGIN
    EXECUTE 'INSERT INTO utilizador (nome_utilizador, palavra_passe, perfil, especialidade) VALUES (''teste.invalido'', ''123'', ''TECNICO'', ''CARPINTARIA'')';
    RAISE EXCEPTION 'FALHOU [2.8]: A base de dados permitiu especialidade inválida!';
EXCEPTION
    WHEN invalid_text_representation THEN
        RAISE NOTICE 'PASSOU [2.8]: Especialidade inválida bloqueada pelo tipo ENUM.';
END $$;


-- =========================================================
-- PARTE 3: CONSULTA DE VERIFICAÇÃO (Separador "Data Output")
-- =========================================================

-- Consultar estado final do inventário de peças (ROL-001 deve estar com 8 unidades)
SELECT codigo, designacao, quantidade_stock
FROM peca
ORDER BY codigo;
