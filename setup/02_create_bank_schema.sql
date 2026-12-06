-- 02_create_bank_schema.sql : schema fictif Atlas Banque
ALTER SESSION SET CONTAINER = FREEPDB1;
CREATE USER bank_owner NO AUTHENTICATION DEFAULT TABLESPACE users QUOTA 200M ON users;
ALTER SESSION SET CURRENT_SCHEMA = bank_owner;
CREATE TABLE customers (
  customer_id  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name    VARCHAR2(100) NOT NULL,
  national_id  VARCHAR2(12)  NOT NULL UNIQUE,
  email        VARCHAR2(120),
  phone        VARCHAR2(20),
  city         VARCHAR2(60),
  created_at   DATE DEFAULT SYSDATE NOT NULL
);
CREATE TABLE accounts (
  account_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id  NUMBER NOT NULL REFERENCES customers (customer_id),
  iban         VARCHAR2(34) NOT NULL UNIQUE,
  account_type VARCHAR2(10) NOT NULL CHECK (account_type IN ('COURANT','EPARGNE')),
  balance      NUMBER(14,2) DEFAULT 0 NOT NULL,
  status       VARCHAR2(10) DEFAULT 'ACTIF' NOT NULL CHECK (status IN ('ACTIF','BLOQUE','CLOS')),
  opened_at    DATE DEFAULT SYSDATE NOT NULL
);
CREATE TABLE transactions (
  txn_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  account_id   NUMBER NOT NULL REFERENCES accounts (account_id),
  txn_date     TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  txn_type     VARCHAR2(10) NOT NULL CHECK (txn_type IN ('DEPOT','RETRAIT','VIREMENT')),
  amount       NUMBER(14,2) NOT NULL CHECK (amount > 0),
  description  VARCHAR2(200)
);
CREATE INDEX ix_accounts_customer ON accounts (customer_id);
CREATE INDEX ix_txn_account ON transactions (account_id);
