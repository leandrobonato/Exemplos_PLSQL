-- =============================================================================
-- Script:      recria_objetos_invalidos.sql
-- Objetivo:    Gera um script SQL com os comandos DROP + DDL de recriação de
--              todos os objetos INVÁLIDOS de um schema (ou de todos), na ordem
--              correta de dependência (package body -> package -> ... -> trigger).
--              Útil após migrações, patches ou upgrades que deixam objetos inválidos.
--
-- Uso:         Execute no SQL*Plus / SQLcl com um usuário que enxergue DBA_OBJECTS
--              (ex.: SYS, SYSTEM). Informe o schema alvo quando solicitado, ou
--              digite ALL para processar todos os schemas de usuário.
--
--                  sqlplus system/senha @recria_objetos_invalidos.sql
--
-- Saída:       Gera o arquivo 'recria_objetos_gerado.sql' via SPOOL. Revise-o
--              antes de executar:
--
--                  @recria_objetos_gerado.sql
--
-- Atenção:     O script gerado contém comandos DROP. Sempre revise antes de rodar
--              em produção.
--
-- Compatível:  Oracle 11g+ (usa DBMS_METADATA.GET_DDL, testado em 19c).
-- =============================================================================

SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 300
SET PAGESIZE 0
SET FEEDBACK OFF
SET TRIMSPOOL ON
SET VERIFY OFF

-- Schema alvo. Informe o nome do schema (ex.: HR) ou ALL para todos.
ACCEPT target_schema CHAR PROMPT 'Schema alvo (ou ALL para todos): '

-- Arquivo de saída gerado por este script
SPOOL recria_objetos_gerado.sql

BEGIN
  DBMS_OUTPUT.PUT_LINE('PROMPT Recriando objetos inválidos...');
  DBMS_OUTPUT.PUT_LINE('PROMPT Gerado em: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
  DBMS_OUTPUT.PUT_LINE('');
END;
/

DECLARE
  CURSOR cur_invalid_objects IS
    SELECT owner, object_name, object_type
      FROM dba_objects
     WHERE status = 'INVALID'
       AND object_type IN ('VIEW', 'PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY', 'TRIGGER')
       AND owner NOT IN (
         'SYS', 'SYSTEM', 'SYSMAN', 'DBSNMP', 'ORDSYS', 'MDSYS', 'OLAPSYS', 'OUTLN', 'WMSYS',
         'XDB', 'CTXSYS', 'DMSYS', 'EXFSYS', 'WKSYS', 'ORDDATA'
       )
       -- Filtra pelo schema informado, ou processa todos quando ALL
       AND (owner = UPPER('&&target_schema') OR UPPER('&&target_schema') = 'ALL')
     ORDER BY
       CASE object_type
         WHEN 'PACKAGE BODY' THEN 1
         WHEN 'PACKAGE'      THEN 2
         WHEN 'PROCEDURE'    THEN 3
         WHEN 'FUNCTION'     THEN 4
         WHEN 'VIEW'         THEN 5
         WHEN 'TRIGGER'      THEN 6
       END;

  v_ddl      CLOB;
  v_drop_sql VARCHAR2(1000);
BEGIN
  FOR obj IN cur_invalid_objects LOOP
    BEGIN
      -- Obtém o DDL de criação do objeto
      v_ddl := DBMS_METADATA.GET_DDL(obj.object_type, obj.object_name, obj.owner);

      -- Monta o comando DROP correspondente
      v_drop_sql := 'DROP ' || obj.object_type || ' "' || obj.owner || '"."' || obj.object_name || '";';

      DBMS_OUTPUT.PUT_LINE('--');
      DBMS_OUTPUT.PUT_LINE('-- Objeto: ' || obj.object_name || ' (' || obj.object_type || ') - ' || obj.owner);
      DBMS_OUTPUT.PUT_LINE('--');
      DBMS_OUTPUT.PUT_LINE(v_drop_sql);
      DBMS_OUTPUT.PUT_LINE('/');
      DBMS_OUTPUT.PUT_LINE(v_ddl || ';');
      DBMS_OUTPUT.PUT_LINE('/');
      DBMS_OUTPUT.PUT_LINE('');

    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('-- ERRO ao gerar DDL para ' || obj.object_name || ': ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('');
    END;
  END LOOP;
END;
/

SPOOL OFF

PROMPT Script gerado: recria_objetos_gerado.sql
PROMPT Revise o conteudo e execute com: @recria_objetos_gerado.sql
