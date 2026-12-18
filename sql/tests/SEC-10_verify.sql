-- Verification test for SEC-10 : every query must return no row
ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT ==== SEC-10 ====
SELECT p.profile AS finding, 'FAILED_LOGIN_ATTEMPTS = ' || p.limit AS detail FROM dba_profiles p WHERE p.resource_name = 'FAILED_LOGIN_ATTEMPTS' AND p.profile IN (SELECT profile FROM dba_users WHERE oracle_maintained = 'N') AND (p.limit = 'UNLIMITED' OR CASE WHEN REGEXP_LIKE(p.limit, '^[0-9]+$') THEN TO_NUMBER(p.limit) ELSE 0 END > 5) ORDER BY p.profile;
PROMPT ==== SEC-11 ====
SELECT p.profile AS finding, 'PASSWORD_LIFE_TIME = ' || p.limit AS detail FROM dba_profiles p WHERE p.resource_name = 'PASSWORD_LIFE_TIME' AND p.profile IN (SELECT profile FROM dba_users WHERE oracle_maintained = 'N') AND (p.limit = 'UNLIMITED' OR CASE WHEN REGEXP_LIKE(p.limit, '^[0-9]+$') THEN TO_NUMBER(p.limit) ELSE 0 END > 90) ORDER BY p.profile;
PROMPT ==== SEC-12 ====
WITH eff AS (SELECT p.profile, p.resource_name, CASE WHEN p.limit = 'DEFAULT' THEN d.limit ELSE p.limit END AS lim FROM dba_profiles p JOIN dba_profiles d ON d.profile = 'DEFAULT' AND d.resource_name = p.resource_name WHERE p.profile IN (SELECT profile FROM dba_users WHERE oracle_maintained = 'N')) SELECT profile AS finding, 'PASSWORD_VERIFY_FUNCTION absente' AS detail FROM eff WHERE resource_name = 'PASSWORD_VERIFY_FUNCTION' AND lim = 'NULL' UNION ALL SELECT profile, 'reutilisation du mot de passe illimitee' FROM (SELECT profile, MAX(CASE WHEN resource_name = 'PASSWORD_REUSE_TIME' THEN lim END) AS t, MAX(CASE WHEN resource_name = 'PASSWORD_REUSE_MAX' THEN lim END) AS m FROM eff GROUP BY profile) WHERE t = 'UNLIMITED' AND m = 'UNLIMITED' ORDER BY 1, 2;

