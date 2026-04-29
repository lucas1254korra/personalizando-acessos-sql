-- ==============================================================================
-- PARTE 2: TRIGGERS (GATILHOS) - Cenário: E-commerce e RH
-- Objetivo: Garantir a integridade referencial, backup lógico e regras de negócio.
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. TRIGGER DE REMOÇÃO: BEFORE DELETE (Cenário E-commerce - Backup de Usuário)
-- ------------------------------------------------------------------------------
-- Pré-requisito: Tabela de backup estruturada para receber os dados
CREATE TABLE IF NOT EXISTS tb_usuarios_excluidos_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario_original INT,
    nome VARCHAR(150),
    email VARCHAR(100),
    data_exclusao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    motivo_log VARCHAR(255)
);

DELIMITER //

CREATE TRIGGER trg_before_delete_usuario
BEFORE DELETE ON usuarios_ecommerce
FOR EACH ROW
BEGIN
    -- Utilização do pseudo-registro OLD para capturar a tupla antes de ser destruída
    INSERT INTO tb_usuarios_excluidos_log (id_usuario_original, nome, email, motivo_log)
    VALUES (OLD.id_usuario, OLD.nome_completo, OLD.email, 'Exclusão solicitada pelo cliente / Remoção do sistema');
END //

DELIMITER ;

-- ------------------------------------------------------------------------------
-- 2. TRIGGER DE ATUALIZAÇÃO: BEFORE UPDATE (Cenário: Colaboradores e Salário)
-- ------------------------------------------------------------------------------
-- Objetivo: Impedir a redução salarial (regra de negócio trabalhista) ao atualizar dados.

DELIMITER //

CREATE TRIGGER trg_before_update_salario_colaborador
BEFORE UPDATE ON colaboradores
FOR EACH ROW
BEGIN
    -- Verificação de integridade: O novo salário (NEW) não pode ser menor que o atual (OLD)
    IF NEW.salario_base < OLD.salario_base THEN
        -- Interrompe a transação lançando um erro customizado (SQLSTATE 45000)
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Erro de Validação: Não é permitida a redução do salário base de um colaborador.';
    END IF;
    
    -- Opcional: Atualizar a data da última modificação automaticamente
    SET NEW.data_ultima_atualizacao = CURRENT_TIMESTAMP;
END //

DELIMITER ;
