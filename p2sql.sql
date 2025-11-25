-- ==========================================================
-- PROVA P2 - TechMaricá Indústria Eletrônica S.A.
-- Aluno: Marcos Vinicius Silva Estrela
-- Tema: Sistema de Controle de Produção
-- ==========================================================

-- 1. DDL: CRIAÇÃO DA ESTRUTURA DO BANCO DE DADOS
-- ==========================================================
DROP DATABASE IF EXISTS techmarica_db;
CREATE DATABASE IF NOT EXISTS techmarica_db;
USE techmarica_db;

-- Tabela de Funcionários
CREATE TABLE funcionarios (
    id_func INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    area_atuacao VARCHAR(50),
    situacao ENUM('Ativo', 'Inativo') DEFAULT 'Ativo'
);

-- Tabela de Máquinas
CREATE TABLE maquinas (
    id_maquina INT AUTO_INCREMENT PRIMARY KEY,
    codigo_maquina VARCHAR(20) UNIQUE NOT NULL, -- Código único para identificar a máquina
    modelo VARCHAR(50) NOT NULL,
    fabricante VARCHAR(50)
);

-- Tabela de Produtos
CREATE TABLE produtos (
    id_prod INT AUTO_INCREMENT PRIMARY KEY,
    codigo_interno VARCHAR(20) UNIQUE NOT NULL,
    nome_comercial VARCHAR(100) NOT NULL,
    responsavel_tecnico VARCHAR(100),
    custo_producao DECIMAL(10, 2) CHECK (custo_producao >= 0), -- O custo não pode ser negativo
    data_criacao DATE NOT NULL -- Necessário para calcular a idade do produto
);

-- Tabela de Ordens de Produção (Relaciona todas as anteriores)
CREATE TABLE ordens_producao (
    id_ordem INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    id_maquina INT NOT NULL,
    id_funcionario INT NOT NULL,
    data_inicio DATETIME DEFAULT CURRENT_TIMESTAMP,
    data_fim DATETIME,
    status VARCHAR(30) DEFAULT 'AGUARDANDO',
    FOREIGN KEY (id_produto) REFERENCES produtos(id_prod),
    FOREIGN KEY (id_maquina) REFERENCES maquinas(id_maquina),
    FOREIGN KEY (id_funcionario) REFERENCES funcionarios(id_func)
);

-- 2. DML: POPULANDO O BANCO DE DADOS
-- ==========================================================

-- Inserindo 5 Funcionários (incluindo inativos para teste de filtro)
INSERT INTO funcionarios (nome, area_atuacao, situacao) VALUES
('Carlos Mendes', 'Montagem', 'Ativo'),
('Fernanda Souza', 'Qualidade', 'Ativo'),
('Roberto Almeida', 'Engenharia', 'Inativo'), -- Funcionário inativo
('Juliana Lima', 'Logística', 'Ativo'),
('Marcos Estrela', 'Supervisão', 'Ativo');

-- Inserindo 3 Máquinas
INSERT INTO maquinas (codigo_maquina, modelo, fabricante) VALUES
('MQ-001', 'Soldadora Wave X', 'TechMachines'),
('MQ-002', 'Insersora SMT 2000', 'Siemens'),
('MQ-003', 'Teste Automatizado v3', 'TestAll');

-- Inserindo 5 Produtos
INSERT INTO produtos (codigo_interno, nome_comercial, responsavel_tecnico, custo_producao, data_criacao) VALUES
('PROD-10', 'Sensor de Proximidade IOT', 'Eng. Silva', 45.50, '2020-05-15'),
('PROD-20', 'Placa Controladora WiFi', 'Eng. Santos', 120.00, '2022-01-10'),
('PROD-30', 'Módulo Inteligente 5G', 'Eng. Silva', 350.00, '2023-08-20'),
('PROD-40', 'Display LED Industrial', 'Eng. Oliveira', 80.00, '2019-11-05'),
('PROD-50', 'Fonte Chaveada 12V', 'Eng. Santos', 25.90, '2021-03-15');

-- Inserindo Ordens de Produção Manuais
INSERT INTO ordens_producao (id_produto, id_maquina, id_funcionario, data_inicio, data_fim, status) VALUES
(1, 1, 1, '2025-11-01 08:00:00', '2025-11-01 12:00:00', 'FINALIZADA'),
(2, 2, 2, '2025-11-02 09:00:00', NULL, 'EM PRODUÇÃO'),
(3, 2, 1, '2025-11-03 10:00:00', NULL, 'EM PRODUÇÃO'),
(4, 3, 4, '2025-11-04 14:00:00', '2025-11-04 18:00:00', 'FINALIZADA'),
(5, 1, 5, '2025-11-05 08:30:00', NULL, 'AGUARDANDO');


-- 3. CONSULTAS SQL AVANÇADAS (SELECTS)
-- ==========================================================

-- A) Listagem completa das ordens com nomes (JOIN entre 4 tabelas)
SELECT 
    op.id_ordem,
    p.nome_comercial AS produto,
    m.modelo AS maquina,
    f.nome AS funcionario,
    DATE_FORMAT(op.data_inicio, '%d/%m/%Y %H:%i') AS inicio,
    op.status
FROM ordens_producao op
INNER JOIN produtos p ON op.id_produto = p.id_prod
INNER JOIN maquinas m ON op.id_maquina = m.id_maquina
INNER JOIN funcionarios f ON op.id_funcionario = f.id_func;

-- B) Filtragem de funcionários inativos
SELECT nome, area_atuacao 
FROM funcionarios 
WHERE situacao = 'Inativo';

-- C) Contagem total de produtos por responsável técnico (Agregação)
SELECT 
    responsavel_tecnico, 
    COUNT(*) AS total_produtos
FROM produtos
GROUP BY responsavel_tecnico;

-- D) Produtos cujo nome começa com 'S' (ou outra letra específica)
SELECT * FROM produtos 
WHERE nome_comercial LIKE 'S%';

-- E) Cálculo da "idade" do produto em anos
SELECT 
    nome_comercial,
    data_criacao,
    TIMESTAMPDIFF(YEAR, data_criacao, CURDATE()) AS anos_catalogo
FROM produtos;


-- 4. OBJETOS AVANÇADOS: VIEW, PROCEDURE E TRIGGER
-- ==========================================================

-- VIEW: Relatório Consolidado para o Gerente
CREATE VIEW v_relatorio_producao AS
SELECT 
    p.codigo_interno,
    p.nome_comercial,
    p.responsavel_tecnico,
    m.codigo_maquina,
    op.status,
    op.data_inicio
FROM ordens_producao op
JOIN produtos p ON op.id_produto = p.id_prod
JOIN maquinas m ON op.id_maquina = m.id_maquina;

-- TESTE DA VIEW:
-- SELECT * FROM v_relatorio_producao;


-- STORED PROCEDURE: Registrar nova ordem automaticamente
DELIMITER //
CREATE PROCEDURE sp_nova_ordem (
    IN p_id_produto INT,
    IN p_id_funcionario INT,
    IN p_id_maquina INT
)
BEGIN
    INSERT INTO ordens_producao (id_produto, id_funcionario, id_maquina, data_inicio, status)
    VALUES (p_id_produto, p_id_funcionario, p_id_maquina, NOW(), 'EM PRODUÇÃO');
    
    SELECT 'Ordem de produção criada com sucesso!' AS Mensagem;
END //
DELIMITER ;

-- TESTE DA PROCEDURE:
-- CALL sp_nova_ordem(1, 5, 3);


-- TRIGGER: Atualizar status para FINALIZADA automaticamente
DELIMITER //
CREATE TRIGGER trg_atualiza_status_fim
BEFORE UPDATE ON ordens_producao
FOR EACH ROW
BEGIN
    -- Se a data fim era nula e agora foi preenchida, muda o status
    IF OLD.data_fim IS NULL AND NEW.data_fim IS NOT NULL THEN
        SET NEW.status = 'FINALIZADA';
    END IF;
END //
DELIMITER ;

-- TESTE DO TRIGGER:
-- UPDATE ordens_producao SET data_fim = NOW() WHERE id_ordem = 2;
-- SELECT * FROM ordens_producao WHERE id_ordem = 2;