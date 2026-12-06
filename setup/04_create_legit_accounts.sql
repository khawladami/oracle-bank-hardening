-- 04_create_legit_accounts.sql : comptes et roles legitimes
ALTER SESSION SET CONTAINER = FREEPDB1;
CREATE PROFILE bank_profile LIMIT
  FAILED_LOGIN_ATTEMPTS 5
  PASSWORD_LIFE_TIME 90
  PASSWORD_LOCK_TIME 1;
CREATE ROLE bank_read_role;
GRANT SELECT ON bank_owner.customers TO bank_read_role;
GRANT SELECT ON bank_owner.accounts TO bank_read_role;
GRANT SELECT ON bank_owner.transactions TO bank_read_role;
CREATE ROLE bank_app_role;
GRANT SELECT ON bank_owner.customers TO bank_app_role;
GRANT SELECT, UPDATE ON bank_owner.accounts TO bank_app_role;
GRANT SELECT, INSERT ON bank_owner.transactions TO bank_app_role;
CREATE USER bank_app IDENTIFIED BY "&bank_app_pwd" PROFILE bank_profile;
GRANT CREATE SESSION TO bank_app;
GRANT bank_app_role TO bank_app;
CREATE USER bank_manager IDENTIFIED BY "&bank_manager_pwd" PROFILE bank_profile;
GRANT CREATE SESSION TO bank_manager;
GRANT bank_read_role TO bank_manager;
