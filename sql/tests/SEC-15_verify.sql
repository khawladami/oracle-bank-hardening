-- Verification test for SEC-15 : every query must return no row
ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT ==== SEC-14 ====
SELECT 'ORA_LOGON_FAILURES' AS finding, 'politique non activee' AS detail FROM dual WHERE NOT EXISTS (SELECT 1 FROM audit_unified_enabled_policies WHERE policy_name = 'ORA_LOGON_FAILURES');
PROMPT ==== SEC-15 ====
SELECT 'ORA_SECURECONFIG / ORA_ACCOUNT_MGMT' AS finding, 'aucune politique administrative activee' AS detail FROM dual WHERE NOT EXISTS (SELECT 1 FROM audit_unified_enabled_policies WHERE policy_name IN ('ORA_SECURECONFIG', 'ORA_ACCOUNT_MGMT')) UNION ALL SELECT 'BANK_OWNER', 'aucune politique d audit active sur les objets du schema' FROM dual WHERE NOT EXISTS (SELECT 1 FROM audit_unified_policies u JOIN audit_unified_enabled_policies e ON e.policy_name = u.policy_name WHERE u.object_schema = 'BANK_OWNER') ORDER BY 1;

