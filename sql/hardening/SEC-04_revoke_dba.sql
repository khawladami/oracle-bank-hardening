-- SEC-04 : revoke DBA from TEST_DBA
-- Related control: SEC-04 | Type: hardening
PROMPT ==== SEC-04 : revoke DBA from TEST_DBA (hardening) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Before
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee = 'TEST_DBA' ORDER BY granted_role;
REVOKE DBA FROM test_dba;
PROMPT -- After
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee = 'TEST_DBA' ORDER BY granted_role;
