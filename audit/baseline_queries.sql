SET PAGESIZE 200 LINESIZE 220 FEEDBACK ON TRIMSPOOL ON DEFINE OFF
WHENEVER SQLERROR CONTINUE
COLUMN username FORMAT A20
COLUMN grantee FORMAT A20
COLUMN granted_role FORMAT A20
COLUMN owner FORMAT A16
COLUMN table_name FORMAT A20
COLUMN privilege FORMAT A30
COLUMN profile FORMAT A20
COLUMN resource_name FORMAT A28
COLUMN limit FORMAT A22
COLUMN name FORMAT A32
COLUMN value FORMAT A44
COLUMN policy_name FORMAT A32
COLUMN account_status FORMAT A16
COLUMN authentication_type FORMAT A16
COLUMN tablespace_name FORMAT A20
PROMPT ##### SEC-01 : comptes inutilises (jamais connectes ou inactifs depuis 90 jours)
SELECT username, account_status, TO_CHAR(last_login, 'YYYY-MM-DD HH24:MI') AS last_login FROM dba_users WHERE oracle_maintained = 'N' AND authentication_type <> 'NONE' AND (last_login IS NULL OR last_login < SYSTIMESTAMP - INTERVAL '90' DAY) ORDER BY username;
PROMPT ##### SEC-02 : etat des comptes non maintenus par Oracle
SELECT username, account_status, authentication_type, profile FROM dba_users WHERE oracle_maintained = 'N' ORDER BY username;
PROMPT ##### SEC-03 : comptes par defaut ouverts et mots de passe par defaut
SELECT username, account_status FROM dba_users WHERE oracle_maintained = 'Y' AND account_status = 'OPEN' ORDER BY username;
SELECT username FROM dba_users_with_defpwd ORDER BY username;
PROMPT ##### SEC-04 : role DBA accorde a des comptes non Oracle
SELECT grantee, granted_role, admin_option FROM dba_role_privs WHERE granted_role = 'DBA' AND grantee NOT IN (SELECT username FROM dba_users WHERE oracle_maintained = 'Y') ORDER BY grantee;
PROMPT ##### SEC-05 : privileges systeme dangereux accordes directement
SELECT grantee, privilege, admin_option FROM dba_sys_privs WHERE privilege IN ('ALTER SYSTEM', 'ALTER DATABASE', 'ALTER USER', 'CREATE USER', 'DROP USER', 'BECOME USER', 'GRANT ANY PRIVILEGE', 'GRANT ANY ROLE', 'GRANT ANY OBJECT PRIVILEGE', 'EXEMPT ACCESS POLICY', 'AUDIT SYSTEM', 'ADMINISTER KEY MANAGEMENT') AND grantee NOT IN (SELECT username FROM dba_users WHERE oracle_maintained = 'Y') AND grantee NOT IN (SELECT role FROM dba_roles WHERE oracle_maintained = 'Y') ORDER BY grantee, privilege;
PROMPT ##### SEC-06 : privileges contenant ANY
SELECT grantee, privilege, admin_option FROM dba_sys_privs WHERE privilege LIKE '%ANY%' AND grantee NOT IN (SELECT username FROM dba_users WHERE oracle_maintained = 'Y') AND grantee NOT IN (SELECT role FROM dba_roles WHERE oracle_maintained = 'Y') ORDER BY grantee, privilege;
PROMPT ##### SEC-07 : roles accordes avec ADMIN OPTION
SELECT grantee, granted_role FROM dba_role_privs WHERE admin_option = 'YES' AND grantee NOT IN (SELECT username FROM dba_users WHERE oracle_maintained = 'Y') AND grantee NOT IN (SELECT role FROM dba_roles WHERE oracle_maintained = 'Y') ORDER BY grantee, granted_role;
PROMPT ##### SEC-08 : privileges objet accordes avec GRANT OPTION
SELECT grantee, owner, table_name, privilege FROM dba_tab_privs WHERE grantable = 'YES' AND owner IN (SELECT username FROM dba_users WHERE oracle_maintained = 'N') ORDER BY grantee, owner, table_name;
PROMPT ##### SEC-09 : privileges accordes a PUBLIC sur les schemas applicatifs
SELECT owner, table_name, privilege FROM dba_tab_privs WHERE grantee = 'PUBLIC' AND owner IN (SELECT username FROM dba_users WHERE oracle_maintained = 'N') ORDER BY owner, table_name, privilege;
PROMPT ##### SEC-10 : tentatives de connexion echouees (profils utilises)
SELECT profile, resource_name, limit FROM dba_profiles WHERE resource_name = 'FAILED_LOGIN_ATTEMPTS' AND profile IN (SELECT profile FROM dba_users WHERE oracle_maintained = 'N') ORDER BY profile;
PROMPT ##### SEC-11 : duree de vie du mot de passe
SELECT profile, resource_name, limit FROM dba_profiles WHERE resource_name = 'PASSWORD_LIFE_TIME' AND profile IN (SELECT profile FROM dba_users WHERE oracle_maintained = 'N') ORDER BY profile;
PROMPT ##### SEC-12 : reutilisation et complexite du mot de passe
SELECT profile, resource_name, limit FROM dba_profiles WHERE resource_name IN ('PASSWORD_REUSE_TIME', 'PASSWORD_REUSE_MAX', 'PASSWORD_VERIFY_FUNCTION') AND profile IN (SELECT profile FROM dba_users WHERE oracle_maintained = 'N') ORDER BY profile, resource_name;
PROMPT ##### SEC-13 : audit unifie disponible
SELECT parameter, value FROM v$option WHERE parameter = 'Unified Auditing';
PROMPT ##### SEC-14 : audit des connexions echouees (politique et evenements)
SELECT policy_name, enabled_option, success, failure FROM audit_unified_enabled_policies WHERE policy_name = 'ORA_LOGON_FAILURES';
SELECT COUNT(1) AS nb_echecs_connexion FROM unified_audit_trail WHERE action_name = 'LOGON' AND return_code <> 0;
PROMPT ##### SEC-15 : audit des actions administratives (politiques actives et politiques sur BANK_OWNER)
SELECT policy_name, enabled_option, success, failure FROM audit_unified_enabled_policies ORDER BY policy_name;
SELECT policy_name, object_schema, object_name, audit_option FROM audit_unified_policies WHERE object_schema = 'BANK_OWNER' ORDER BY policy_name;
PROMPT ##### SEC-16 : exposition de l ecouteur (partie SQL, partie systeme dans run_baseline.ps1)
SELECT name, value FROM v$parameter WHERE name IN ('local_listener', 'remote_listener', 'dispatchers') ORDER BY name;
PROMPT ##### SEC-17 : services Oracle exposes (ports publies dans run_baseline.ps1)
SELECT name, network_name FROM v$services ORDER BY name;
PROMPT ##### SEC-18 : parametres sensibles, wallet et chiffrement des tablespaces
SELECT name, value FROM v$parameter WHERE name IN ('audit_sys_operations', 'audit_trail', 'remote_login_passwordfile', 'o7_dictionary_accessibility', 'os_roles', 'sec_max_failed_login_attempts', 'sec_return_server_release_banner') ORDER BY name;
SELECT wrl_type, status, wallet_type FROM v$encryption_wallet;
SELECT tablespace_name, encrypted FROM dba_tablespaces ORDER BY tablespace_name;
