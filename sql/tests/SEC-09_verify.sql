-- Verification test for SEC-09 : every query must return no row
ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT ==== SEC-09 ====
SELECT owner || '.' || table_name AS finding, privilege AS detail FROM dba_tab_privs WHERE grantee = 'PUBLIC' AND owner IN (SELECT username FROM dba_users WHERE oracle_maintained = 'N') ORDER BY owner, table_name, privilege;

