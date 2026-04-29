-- ==============================================================================
-- PARTE 1: VISÕES (VIEWS) E PERMISSÕES DE ACESSO - Cenário: Company
-- Objetivo: Criar abstrações de dados para segurança e simplificação de consultas.
-- ==============================================================================

-- 1. Número de empregados por departamento e localidade
CREATE OR REPLACE VIEW vw_qtd_empregados_dept_local AS
SELECT 
    d.Dname AS Departamento, 
    l.Dlocation AS Localidade, 
    COUNT(e.Ssn) AS Total_Empregados
FROM department d
JOIN dept_locations l ON d.Dnumber = l.Dnumber
LEFT JOIN employee e ON d.Dnumber = e.Dno
GROUP BY d.Dname, l.Dlocation;

-- 2. Lista de departamentos e seus gerentes
CREATE OR REPLACE VIEW vw_departamentos_gerentes AS
SELECT 
    d.Dname AS Departamento, 
    e.Fname AS Nome_Gerente, 
    e.Lname AS Sobrenome_Gerente, 
    d.Mgr_start_date AS Data_Inicio_Gerencia
FROM department d
JOIN employee e ON d.Mgr_ssn = e.Ssn;

-- 3. Projetos com maior número de empregados (Ordenação Descendente)
CREATE OR REPLACE VIEW vw_projetos_maior_volume_empregados AS
SELECT 
    p.Pname AS Nome_Projeto, 
    COUNT(w.Essn) AS Total_Empregados
FROM project p
JOIN works_on w ON p.Pnumber = w.Pno
GROUP BY p.Pname
ORDER BY Total_Empregados DESC;

-- 4. Lista de projetos, departamentos e gerentes
CREATE OR REPLACE VIEW vw_projetos_dept_gerentes AS
SELECT 
    p.Pname AS Projeto, 
    d.Dname AS Departamento, 
    e.Fname AS Nome_Gerente, 
    e.Lname AS Sobrenome_Gerente
FROM project p
JOIN department d ON p.Dnum = d.Dnumber
JOIN employee e ON d.Mgr_ssn = e.Ssn;

-- 5. Quais empregados possuem dependentes e se são gerentes
-- Utilização de subquery (EXISTS) para performance na verificação de dependentes
CREATE OR REPLACE VIEW vw_empregados_dependentes_status_gerente AS
SELECT 
    e.Fname AS Nome, 
    e.Lname AS Sobrenome,
    (SELECT COUNT(*) FROM dependent dep WHERE dep.Essn = e.Ssn) AS Qtd_Dependentes,
    CASE 
        WHEN d.Mgr_ssn IS NOT NULL THEN 'Sim' 
        ELSE 'Não' 
    END AS E_Gerente
FROM employee e
LEFT JOIN department d ON e.Ssn = d.Mgr_ssn
WHERE EXISTS (SELECT 1 FROM dependent dep WHERE dep.Essn = e.Ssn);


-- ==============================================================================
-- DCL: DEFINIÇÃO DE PERMISSÕES E USUÁRIOS
-- ==============================================================================

-- Criação do usuário Gerente
CREATE USER 'usuario_gerente'@'localhost' IDENTIFIED BY 'senha_forte_gerente_123';

-- Concedendo acesso total às views de negócio e dados organizacionais
GRANT SELECT ON vw_qtd_empregados_dept_local TO 'usuario_gerente'@'localhost';
GRANT SELECT ON vw_departamentos_gerentes TO 'usuario_gerente'@'localhost';
GRANT SELECT ON vw_projetos_dept_gerentes TO 'usuario_gerente'@'localhost';
GRANT SELECT ON vw_empregados_dependentes_status_gerente TO 'usuario_gerente'@'localhost';
-- Acesso direto às tabelas base de RH
GRANT SELECT, INSERT, UPDATE ON employee TO 'usuario_gerente'@'localhost';
GRANT SELECT, INSERT, UPDATE ON department TO 'usuario_gerente'@'localhost';

-- Criação do usuário Empregado (Acesso Restrito)
CREATE USER 'usuario_empregado'@'localhost' IDENTIFIED BY 'senha_empregado_123';

-- Concedendo acesso apenas à view de projetos gerais
GRANT SELECT ON vw_projetos_maior_volume_empregados TO 'usuario_empregado'@'localhost';

-- Revogando qualquer possibilidade de acesso a dados de gerentes ou departamentos
REVOKE ALL PRIVILEGES ON department FROM 'usuario_empregado'@'localhost';
REVOKE ALL PRIVILEGES ON vw_departamentos_gerentes FROM 'usuario_empregado'@'localhost';

FLUSH PRIVILEGES;
