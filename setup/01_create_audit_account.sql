-- 01_create_audit_account.sql : compte d'audit a moindre privilege
ALTER SESSION SET CONTAINER = FREEPDB1;
CREATE USER sec_auditor IDENTIFIED BY "&db_password";
GRANT CREATE SESSION TO sec_auditor;
GRANT SELECT_CATALOG_ROLE TO sec_auditor;
GRANT AUDIT_VIEWER TO sec_auditor;

GRANT SELECT ON sys.dba_users_with_defpwd TO sec_auditor;
