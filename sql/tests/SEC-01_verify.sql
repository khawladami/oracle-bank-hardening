-- Verification test for SEC-01 : every query must return no row
ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT ==== SEC-01 ====
SELECT username AS finding, account_status AS detail FROM dba_users WHERE oracle_maintained = 'N' AND authentication_type <> 'NONE' AND account_status = 'OPEN' AND (last_login IS NULL OR last_login < SYSTIMESTAMP - INTERVAL '90' DAY) ORDER BY username;
PROMPT ==== SEC-02 ====
SELECT username AS finding, profile AS detail FROM dba_users WHERE oracle_maintained = 'N' AND account_status = 'OPEN' ORDER BY username;

