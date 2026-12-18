-- Verification test for SEC-18 : every query must return no row
ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT ==== SEC-18 ====
SELECT name AS finding, 'valeur ' || value || ' (attendu TRUE)' AS detail FROM v$parameter WHERE name = 'audit_sys_operations' AND UPPER(value) <> 'TRUE' UNION ALL SELECT name, 'valeur ' || value || ' (attendu FALSE)' FROM v$parameter WHERE name IN ('o7_dictionary_accessibility', 'os_roles', 'remote_os_authent') AND UPPER(value) = 'TRUE' UNION ALL SELECT tablespace_name, 'tablespace non chiffre' FROM dba_tablespaces WHERE tablespace_name = 'USERS' AND encrypted = 'NO' ORDER BY 1;

