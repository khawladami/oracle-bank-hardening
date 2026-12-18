-- SEC-09 : restore PUBLIC SELECT on CUSTOMERS
-- Related control: SEC-09 | Type: rollback
PROMPT ==== SEC-09 : restore PUBLIC SELECT on CUSTOMERS (rollback) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Before
SELECT table_name, privilege FROM dba_tab_privs WHERE grantee = 'PUBLIC' AND owner = 'BANK_OWNER' ORDER BY table_name;
GRANT SELECT ON bank_owner.customers TO PUBLIC;
PROMPT -- After
SELECT table_name, privilege FROM dba_tab_privs WHERE grantee = 'PUBLIC' AND owner = 'BANK_OWNER' ORDER BY table_name;
