-- SEC-03 : secure SCOTT default password
-- Related control: SEC-03 | Type: hardening
PROMPT ==== SEC-03 : secure SCOTT default password (hardening) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Before
SELECT username FROM dba_users_with_defpwd WHERE username = 'SCOTT';
DECLARE
  v_pwd VARCHAR2(40);
BEGIN
  v_pwd := 'Z' || DBMS_RANDOM.STRING('X', 20) || '9a';
  EXECUTE IMMEDIATE 'ALTER USER scott IDENTIFIED BY "' || v_pwd || '" ACCOUNT LOCK';
END;
/
PROMPT -- After (no row expected)
SELECT username FROM dba_users_with_defpwd WHERE username = 'SCOTT';
SELECT username, account_status FROM dba_users WHERE username = 'SCOTT';
