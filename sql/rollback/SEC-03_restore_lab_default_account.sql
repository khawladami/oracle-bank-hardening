-- SEC-03 : restore SCOTT lab password
-- Related control: SEC-03 | Type: rollback
PROMPT ==== SEC-03 : restore SCOTT lab password (rollback) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Before
SELECT username, account_status FROM dba_users WHERE username = 'SCOTT';
ALTER USER scott IDENTIFIED BY tiger ACCOUNT UNLOCK;
PROMPT -- After
SELECT username FROM dba_users_with_defpwd WHERE username = 'SCOTT';
