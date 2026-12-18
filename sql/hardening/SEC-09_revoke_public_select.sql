-- SEC-09 : revoke PUBLIC access to bank tables
-- Related control: SEC-09 | Type: hardening
PROMPT ==== SEC-09 : revoke PUBLIC access to bank tables (hardening) ====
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
REVOKE SELECT ON bank_owner.customers FROM PUBLIC;
PROMPT -- After (no row expected)
SELECT table_name, privilege FROM dba_tab_privs WHERE grantee = 'PUBLIC' AND owner = 'BANK_OWNER' ORDER BY table_name;
