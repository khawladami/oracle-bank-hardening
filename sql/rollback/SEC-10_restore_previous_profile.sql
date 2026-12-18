-- SEC-10 : restore previous weak profile
-- Related control: SEC-10 | Type: rollback
PROMPT ==== SEC-10 : restore previous weak profile (rollback) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Before
SELECT username, profile FROM dba_users WHERE oracle_maintained = 'N' ORDER BY username;
CREATE PROFILE bank_weak_profile LIMIT FAILED_LOGIN_ATTEMPTS UNLIMITED PASSWORD_LIFE_TIME UNLIMITED PASSWORD_REUSE_MAX UNLIMITED PASSWORD_REUSE_TIME UNLIMITED PASSWORD_VERIFY_FUNCTION NULL;
ALTER USER scott PROFILE bank_weak_profile;
ALTER USER old_employee PROFILE bank_weak_profile;
ALTER USER test_dba PROFILE bank_weak_profile;
ALTER USER sec_auditor PROFILE DEFAULT;
ALTER USER bank_owner PROFILE DEFAULT;
ALTER USER pdbadmin PROFILE DEFAULT;
ALTER PROFILE bank_profile LIMIT PASSWORD_REUSE_MAX DEFAULT PASSWORD_REUSE_TIME DEFAULT PASSWORD_VERIFY_FUNCTION DEFAULT;
DROP FUNCTION sys.bank_pwd_verify;
PROMPT -- After
SELECT username, profile FROM dba_users WHERE oracle_maintained = 'N' ORDER BY username;
