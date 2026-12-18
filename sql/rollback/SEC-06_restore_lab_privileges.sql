-- SEC-06 : restore SELECT ANY TABLE for BANK_APP
-- Related control: SEC-06 | Type: rollback
PROMPT ==== SEC-06 : restore SELECT ANY TABLE for BANK_APP (rollback) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Before
SELECT grantee, privilege FROM dba_sys_privs WHERE grantee = 'BANK_APP' ORDER BY privilege;
GRANT SELECT ANY TABLE TO bank_app;
PROMPT -- After
SELECT grantee, privilege FROM dba_sys_privs WHERE grantee = 'BANK_APP' ORDER BY privilege;
