-- =============================================================================
-- Script:      captura_erros_sql.sql
-- Objetivo:    Auditoria centralizada de erros de servidor (ORA-xxxxx) do banco.
--              Cria uma tabela de log e uma trigger AFTER SERVERERROR que grava,
--              para cada erro disparado no banco, o usuário, a mensagem completa
--              (todos os níveis da pilha) e o comando SQL que originou o erro.
--
-- Uso:         Conecte-se com um usuário com privilégio ADMINISTER DATABASE TRIGGER
--              (normalmente SYS ou SYSTEM) e execute o script inteiro.
--
--                  sqlplus / as sysdba @captura_erros_sql.sql
--
-- Consulta:    SELECT datahora, usuario, msg_erro, stmt_erro
--                FROM erros_sql
--               ORDER BY datahora DESC;
--
-- Observações: - A trigger é AFTER SERVERERROR ON DATABASE: vale para todo o banco.
--              - Considere um job de expurgo para a tabela ERROS_SQL, pois em
--                ambientes com muitos erros ela pode crescer rapidamente.
--
-- Compatível:  Oracle 11g+ (testado em 19c).
-- =============================================================================

CREATE TABLE erros_sql (
  data      DATE,
  usuario   VARCHAR2(30),
  msg_erro  CLOB,
  stmt_erro CLOB,
  datahora  TIMESTAMP DEFAULT SYSDATE
);
/

CREATE OR REPLACE TRIGGER captura_sqlerros
AFTER SERVERERROR ON DATABASE
DECLARE
  sql_text  ORA_NAME_LIST_T;
  msg_erro  LONG;
  stmt_erro LONG;
BEGIN
  -- Concatena todos os níveis da pilha de erro
  FOR depth IN 1 .. ORA_SERVER_ERROR_DEPTH LOOP
    msg_erro := msg_erro || ORA_SERVER_ERROR_MSG(depth);
  END LOOP;

  -- Reconstrói o comando SQL que originou o erro
  FOR i IN 1 .. ORA_SQL_TXT(sql_text) LOOP
    stmt_erro := stmt_erro || sql_text(i);
  END LOOP;

  INSERT INTO erros_sql (data, usuario, msg_erro, stmt_erro, datahora)
  VALUES (SYSDATE, ORA_LOGIN_USER, msg_erro, stmt_erro, SYSDATE);
END;
/
