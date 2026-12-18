-- Verification test for SEC-07 : every query must return no row
ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT ==== SEC-07 ====
SELECT grantee AS finding, granted_role AS detail FROM dba_role_privs WHERE admin_option = 'YES' AND grantee NOT IN (SELECT username FROM dba_users WHERE oracle_maintained = 'Y') AND grantee NOT IN (SELECT role FROM dba_roles WHERE oracle_maintained = 'Y') ORDER BY grantee, granted_role;

