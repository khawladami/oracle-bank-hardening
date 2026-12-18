-- SEC-06 : revoke SELECT ANY TABLE from BANK_APP
-- Related control: SEC-06 | Type: hardening
PROMPT ==== SEC-06 : revoke SELECT ANY TABLE from BANK_APP (hardening) ====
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
REVOKE SELECT ANY TABLE FROM bank_app;
PROMPT -- After
SELECT grantee, privilege FROM dba_sys_privs WHERE grantee = 'BANK_APP' ORDER BY privilege;
SELECT table_name, privilege FROM dba_tab_privs WHERE grantee = 'BANK_APP' AND owner = 'BANK_OWNER' ORDER BY table_name, privilege;
