-- 99_verify_env.sql : verification de la base cible
ALTER SESSION SET CONTAINER = FREEPDB1;
WHENEVER SQLERROR CONTINUE
SET FEEDBACK ON PAGESIZE 100 LINESIZE 160
COL username FORMAT A15
COL profile FORMAT A18
COL account_status FORMAT A16
COL grantee FORMAT A15
COL privilege FORMAT A20
COL table_name FORMAT A14
PROMPT === Comptages
SELECT 'CUSTOMERS' AS table_name, COUNT(*) AS nb FROM bank_owner.customers
UNION ALL SELECT 'ACCOUNTS', COUNT(*) FROM bank_owner.accounts
UNION ALL SELECT 'TRANSACTIONS', COUNT(*) FROM bank_owner.transactions;
PROMPT === Comptes non maintenus par Oracle
SELECT username, profile, account_status, TO_CHAR(last_login, 'YYYY-MM-DD HH24:MI') AS last_login
FROM dba_users WHERE oracle_maintained = 'N' ORDER BY username;
PROMPT === V01 : mot de passe par defaut
SELECT username FROM dba_users_with_defpwd WHERE username = 'SCOTT';
PROMPT === V02 : role DBA
SELECT grantee FROM dba_role_privs WHERE granted_role = 'DBA' AND grantee = 'TEST_DBA';
PROMPT === V04 : droits de PUBLIC sur le schema bancaire
SELECT table_name, privilege FROM dba_tab_privs WHERE grantee = 'PUBLIC' AND owner = 'BANK_OWNER';
PROMPT === V05 : privileges ANY de BANK_APP
SELECT privilege FROM dba_sys_privs WHERE grantee = 'BANK_APP' AND privilege LIKE '%ANY%';
