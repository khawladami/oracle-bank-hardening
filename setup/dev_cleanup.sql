-- setup/dev_cleanup.sql : supprime les objets de demonstration (pas SEC_AUDITOR)
-- A utiliser seulement pendant la mise au point, pour rejouer les scripts 02 a 05.
ALTER SESSION SET CONTAINER = FREEPDB1;
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username IN
            ('BANK_OWNER','BANK_APP','BANK_MANAGER','TEST_DBA','OLD_EMPLOYEE','SCOTT')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
  FOR r IN (SELECT role FROM dba_roles WHERE role IN ('BANK_READ_ROLE','BANK_APP_ROLE')) LOOP
    EXECUTE IMMEDIATE 'DROP ROLE ' || r.role;
  END LOOP;
  FOR p IN (SELECT DISTINCT profile FROM dba_profiles
            WHERE profile IN ('BANK_PROFILE','BANK_WEAK_PROFILE')) LOOP
    EXECUTE IMMEDIATE 'DROP PROFILE ' || p.profile;
  END LOOP;
END;
/
