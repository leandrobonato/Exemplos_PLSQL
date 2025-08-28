SET SERVEROUTPUT ON
SET LINESIZE 300
SET PAGESIZE 0
SET FEEDBACK OFF
SET TRIMSpool ON
SET VERIFY OFF

-- Arquivo de saída (opcional, se usar spool)
SPOOL recria_objetos_invalidos.sql

BEGIN
  DBMS_OUTPUT.PUT_LINE('PROMPT Recriando objetos inválidos...');
  DBMS_OUTPUT.PUT_LINE('PROMPT Gerado em: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
  DBMS_OUTPUT.PUT_LINE('');
END;
/

-- Cursor para objetos inválidos relevantes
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
      AND owner = 'VIASOFTMCP'  -- ? Mude para o schema desejado ou remova para todos
    ORDER BY 
      CASE object_type 
        WHEN 'PACKAGE BODY' THEN 1 
        WHEN 'PACKAGE' THEN 2 
        WHEN 'PROCEDURE' THEN 3 
        WHEN 'FUNCTION' THEN 4 
        WHEN 'VIEW' THEN 5 
        WHEN 'TRIGGER' THEN 6 
      END;

  v_ddl CLOB;
  v_drop_sql VARCHAR2(1000);
BEGIN
  FOR obj IN cur_invalid_objects LOOP
    BEGIN
      -- Obter DDL de criação
      v_ddl := DBMS_METADATA.GET_DDL(obj.object_type, obj.object_name, obj.owner);

      -- Gerar comando DROP
      v_drop_sql := 'DROP ' || obj.object_type || ' "' || obj.owner || '"."' || obj.object_name || '";';

      -- Escrever no output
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

PROMPT Script gerado: recria_objetos_invalidos.sql
PROMPT Execute com: @recria_objetos_invalidos.sql