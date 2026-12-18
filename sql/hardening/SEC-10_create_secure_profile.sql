-- SEC-10 : secure password profile (also SEC-11, SEC-12)
-- Related control: SEC-10 | Type: hardening
PROMPT ==== SEC-10 : secure password profile (also SEC-11, SEC-12) (hardening) ====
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
CREATE OR REPLACE FUNCTION sys.bank_pwd_verify (username VARCHAR2, password VARCHAR2, old_password VARCHAR2) RETURN BOOLEAN IS
BEGIN
  IF LENGTH(password) < 12 THEN
    RAISE_APPLICATION_ERROR(-20010, 'Password too short (minimum 12 characters)');
  END IF;
  IF NOT REGEXP_LIKE(password, '[0-9]') THEN
    RAISE_APPLICATION_ERROR(-20011, 'Password must contain a digit');
  END IF;
  IF NOT REGEXP_LIKE(password, '[A-Z]') THEN
    RAISE_APPLICATION_ERROR(-20012, 'Password must contain an uppercase letter');
  END IF;
  IF INSTR(UPPER(password), UPPER(username)) > 0 THEN
    RAISE_APPLICATION_ERROR(-20013, 'Password must not contain the user name');
  END IF;
  RETURN TRUE;
END;
/
ALTER PROFILE bank_profile LIMIT PASSWORD_REUSE_MAX 5 PASSWORD_REUSE_TIME UNLIMITED PASSWORD_VERIFY_FUNCTION bank_pwd_verify;
ALTER USER scott PROFILE bank_profile;
ALTER USER old_employee PROFILE bank_profile;
ALTER USER test_dba PROFILE bank_profile;
ALTER USER sec_auditor PROFILE bank_profile;
ALTER USER bank_owner PROFILE bank_profile;
ALTER USER pdbadmin PROFILE bank_profile;
DROP PROFILE bank_weak_profile;
PROMPT -- After
SELECT username, profile FROM dba_users WHERE oracle_maintained = 'N' ORDER BY username;
SELECT resource_name, limit FROM dba_profiles WHERE profile = 'BANK_PROFILE' AND resource_name IN ('FAILED_LOGIN_ATTEMPTS','PASSWORD_LIFE_TIME','PASSWORD_REUSE_MAX','PASSWORD_REUSE_TIME','PASSWORD_VERIFY_FUNCTION') ORDER BY resource_name;
