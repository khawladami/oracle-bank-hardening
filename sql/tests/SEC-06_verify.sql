-- Verification test for SEC-06 : every query must return no row
ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT ==== SEC-06 ====
SELECT grantee AS finding, privilege AS detail FROM dba_sys_privs WHERE privilege LIKE '%ANY%' AND grantee NOT IN (SELECT username FROM dba_users WHERE oracle_maintained = 'Y') AND grantee NOT IN (SELECT role FROM dba_roles WHERE oracle_maintained = 'Y') ORDER BY grantee, privilege;

