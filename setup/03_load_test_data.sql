-- 03_load_test_data.sql : donnees fictives reproductibles (300 clients)
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA = bank_owner;
EXEC DBMS_RANDOM.SEED(2026)
INSERT INTO customers (full_name, national_id, email, phone, city)
SELECT DECODE(TRUNC(DBMS_RANDOM.VALUE(1, 11)), 1, 'Amine', 2, 'Salma', 3, 'Youssef', 4, 'Nadia',
              5, 'Karim', 6, 'Leila', 7, 'Omar', 8, 'Sara', 9, 'Hamza', 'Imane')
       || ' ' ||
       DECODE(TRUNC(DBMS_RANDOM.VALUE(1, 11)), 1, 'Alaoui', 2, 'Bennani', 3, 'Cherkaoui',
              4, 'Darif', 5, 'Fassi', 6, 'Gharbi', 7, 'Haddad', 8, 'Idrissi', 9, 'Jabri',
              'Kettani'),
       'XX' || LPAD(level, 6, '0'),
       'client' || level || '@atlas-banque.test',
       '06' || LPAD(TRUNC(DBMS_RANDOM.VALUE(0, 100000000)), 8, '0'),
       DECODE(TRUNC(DBMS_RANDOM.VALUE(1, 6)), 1, 'Casablanca', 2, 'Rabat', 3, 'Fes',
              4, 'Marrakech', 'Tanger')
FROM dual CONNECT BY level <= 300;
INSERT INTO accounts (customer_id, iban, account_type, balance)
SELECT c.customer_id,
       'XX00ATLAS' || LPAD(c.customer_id * 10 + k.n, 12, '0'),
       DECODE(k.n, 1, 'COURANT', 'EPARGNE'),
       ROUND(DBMS_RANDOM.VALUE(0, 200000), 2)
FROM customers c
CROSS JOIN (SELECT level AS n FROM dual CONNECT BY level <= 2) k
WHERE k.n = 1 OR MOD(c.customer_id, 5) < 3;
INSERT INTO transactions (account_id, txn_date, txn_type, amount, description)
SELECT a.account_id,
       TIMESTAMP '2026-12-01 00:00:00' - NUMTODSINTERVAL(TRUNC(DBMS_RANDOM.VALUE(0, 525600)), 'MINUTE'),
       DECODE(TRUNC(DBMS_RANDOM.VALUE(1, 4)), 1, 'DEPOT', 2, 'RETRAIT', 'VIREMENT'),
       ROUND(DBMS_RANDOM.VALUE(10, 5000), 2),
       'Operation de test'
FROM accounts a
CROSS JOIN (SELECT level AS n FROM dual CONNECT BY level <= 3) t;
COMMIT;

