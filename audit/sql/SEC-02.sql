SELECT username AS finding, profile AS detail FROM dba_users WHERE oracle_maintained = 'N' AND account_status = 'OPEN' ORDER BY username;
