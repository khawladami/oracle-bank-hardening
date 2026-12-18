-- Verification test for SEC-03 : every query must return no row
ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT ==== SEC-03 ====
SELECT username AS finding, 'compte Oracle ouvert' AS detail FROM dba_users WHERE oracle_maintained = 'Y' AND account_status = 'OPEN' AND username NOT IN ('SYS', 'SYSTEM', 'SYSRAC') UNION ALL SELECT username, 'mot de passe par defaut' FROM dba_users_with_defpwd ORDER BY 1;

