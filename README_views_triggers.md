# Desafio SQL: Views, DCL e Triggers 🛡️

Este repositório contém os scripts SQL desenvolvidos para resolver o desafio técnico focado em segurança de dados, abstração de esquemas e execução de rotinas automatizadas no SGBD.

## 🗂️ Estrutura do Projeto

### 1. `views_e_permissoes_company.sql`
Demonstração de abstração de dados e Data Control Language (DCL).
* **Views Criadas**: Foram criadas 5 visões utilizando JOINs complexos, subqueries com `EXISTS` (para ganho de performance em relação ao `IN`), e funções de agregação estruturadas.
* **Segurança DCL**: 
  * Perfil `Gerente`: Concedido privilégio de leitura/escrita em dados estratégicos.
  * Perfil `Empregado`: Segmentação rigorosa (*Princípio do Menor Privilégio*), impedindo o acesso a visões e tabelas que expõem informações de gestão ou departamentos.

### 2. `triggers_ecommerce_rh.sql`
Implementação de regras de negócio acionadas via SGBD, essenciais para sistemas que lidam com risco e auditoria de dados.
* **`trg_before_delete_usuario`**: Atua como um *Soft Delete* lógico. Antes do comando `DELETE` efetivar a destruição da tupla no e-commerce, o pseudo-registro `OLD` é acionado para salvar os dados em uma tabela de log/auditoria.
* **`trg_before_update_salario_colaborador`**: Utiliza a validação entre os pseudo-registros `NEW` (dado de entrada) e `OLD` (dado atual). Em caso de tentativa de redução salarial, o Trigger aborta a transação e retorna a exceção via `SIGNAL SQLSTATE`.

## ⚙️ Como executar
Recomenda-se rodar os scripts em um banco relacional como MySQL/MariaDB.
1. Crie o esquema base (tabelas do cenário Company/Ecommerce).
2. Execute o arquivo de Views para criar as visões e definir as restrições de permissão de usuário.
3. Execute o arquivo de Triggers, prestando atenção à troca de `DELIMITER` exigida pelo SGBD.

---
*Projeto com foco em integridade de dados e arquitetura relacional.*
