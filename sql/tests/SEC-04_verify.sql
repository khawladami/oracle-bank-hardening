-- Verification test for SEC-04 : every query must return no row
ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT ==== SEC-04 ====
SELECT grantee AS finding, granted_role AS detail FROM dba_role_privs WHERE granted_role = 'DBA' AND grantee NOT IN (SELECT username FROM dba_users WHERE oracle_maintained = 'Y') ORDER BY grantee;

