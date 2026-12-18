ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT grantee, privilege, table_name FROM dba_tab_privs WHERE owner = 'BANK_OWNER' ORDER BY grantee, table_name, privilege;
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee IN ('BANK_APP','BANK_MANAGER','SEC_AUDITOR','TEST_DBA','SCOTT','OLD_EMPLOYEE','PDBADMIN') ORDER BY grantee;
