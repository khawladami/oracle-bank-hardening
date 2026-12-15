SELECT 'ORA_LOGON_FAILURES' AS finding, 'politique non activee' AS detail FROM dual WHERE NOT EXISTS (SELECT 1 FROM audit_unified_enabled_policies WHERE policy_name = 'ORA_LOGON_FAILURES');
