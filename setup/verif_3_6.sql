ALTER SESSION SET CONTAINER = FREEPDB1;
SET FEEDBACK OFF PAGESIZE 100 LINESIZE 140
COL controle FORMAT A44
COL trouve FORMAT 99999
COL attendu FORMAT 99999
WITH r AS (
  SELECT 'Nombre de clients' AS controle, (SELECT COUNT(*) FROM bank_owner.customers) AS trouve, 300 AS attendu FROM dual
  UNION ALL SELECT 'Nombre de comptes', (SELECT COUNT(*) FROM bank_owner.accounts), 480 FROM dual
  UNION ALL SELECT 'Comptes courants', (SELECT COUNT(*) FROM bank_owner.accounts WHERE account_type = 'COURANT'), 300 FROM dual
  UNION ALL SELECT 'Comptes epargne', (SELECT COUNT(*) FROM bank_owner.accounts WHERE account_type = 'EPARGNE'), 180 FROM dual
  UNION ALL SELECT 'Nombre de transactions', (SELECT COUNT(*) FROM bank_owner.transactions), 1440 FROM dual
  UNION ALL SELECT 'Clients sans compte', (SELECT COUNT(*) FROM bank_owner.customers c WHERE NOT EXISTS (SELECT 1 FROM bank_owner.accounts a WHERE a.customer_id = c.customer_id)), 0 FROM dual
  UNION ALL SELECT 'Comptes sans exactement 3 transactions', (SELECT COUNT(*) FROM (SELECT a.account_id FROM bank_owner.accounts a LEFT JOIN bank_owner.transactions t ON t.account_id = a.account_id GROUP BY a.account_id HAVING COUNT(t.txn_id) <> 3)), 0 FROM dual
  UNION ALL SELECT 'Soldes hors de 0 a 200000', (SELECT COUNT(*) FROM bank_owner.accounts WHERE balance < 0 OR balance > 200000), 0 FROM dual
  UNION ALL SELECT 'Montants hors de 10 a 5000', (SELECT COUNT(*) FROM bank_owner.transactions WHERE amount < 10 OR amount > 5000), 0 FROM dual
  UNION ALL SELECT 'Transactions hors des 12 derniers mois', (SELECT COUNT(*) FROM bank_owner.transactions WHERE txn_date < TIMESTAMP '2025-12-01 00:00:00' OR txn_date > TIMESTAMP '2026-12-01 00:00:00'), 0 FROM dual
  UNION ALL SELECT 'E-mails hors domaine .test', (SELECT COUNT(*) FROM bank_owner.customers WHERE email NOT LIKE '%@atlas-banque.test'), 0 FROM dual
  UNION ALL SELECT 'Identifiants nationaux hors format XX', (SELECT COUNT(*) FROM bank_owner.customers WHERE national_id NOT LIKE 'XX%'), 0 FROM dual
  UNION ALL SELECT 'IBAN en double', (SELECT COUNT(*) - COUNT(DISTINCT iban) FROM bank_owner.accounts), 0 FROM dual
)
SELECT controle, trouve, attendu, CASE WHEN trouve = attendu THEN 'OK' ELSE 'ECART' END AS statut FROM r;
SET FEEDBACK ON
SELECT SUM(balance) AS somme_soldes FROM bank_owner.accounts;
SELECT SUM(amount) AS somme_montants FROM bank_owner.transactions;
