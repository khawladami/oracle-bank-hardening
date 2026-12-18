-- SEC-01 : unlock lab accounts
-- Related control: SEC-01 | Type: rollback
PROMPT ==== SEC-01 : unlock lab accounts (rollback) ====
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
ALTER USER old_employee ACCOUNT UNLOCK;
ALTER USER scott ACCOUNT UNLOCK;
ALTER USER test_dba ACCOUNT UNLOCK;
PROMPT -- After
SELECT username, account_status FROM dba_users WHERE username IN ('OLD_EMPLOYEE','SCOTT','TEST_DBA') ORDER BY username;
