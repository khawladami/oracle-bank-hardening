-- SEC-01 : lock unused accounts
-- Related control: SEC-01 | Type: hardening
PROMPT ==== SEC-01 : lock unused accounts (hardening) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Before
SELECT username, account_status FROM dba_users WHERE username IN ('OLD_EMPLOYEE','SCOTT','TEST_DBA') ORDER BY username;
ALTER USER old_employee ACCOUNT LOCK;
ALTER USER scott ACCOUNT LOCK;
ALTER USER test_dba ACCOUNT LOCK;
PROMPT -- After
SELECT username, account_status FROM dba_users WHERE username IN ('OLD_EMPLOYEE','SCOTT','TEST_DBA') ORDER BY username;
