SELECT 'Unified Auditing' AS finding, 'audit unifie non disponible' AS detail FROM dual WHERE NOT EXISTS (SELECT 1 FROM v$option WHERE parameter = 'Unified Auditing' AND value = 'TRUE');
