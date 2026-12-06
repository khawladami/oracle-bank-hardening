-- 05_inject_vulnerabilities.sql : mauvaises configurations VOLONTAIRES (voir V01 a V09)
ALTER SESSION SET CONTAINER = FREEPDB1;
-- V06 : profil faible (aucune limite, aucune verification de mot de passe)
CREATE PROFILE bank_weak_profile LIMIT
  FAILED_LOGIN_ATTEMPTS UNLIMITED
  PASSWORD_LIFE_TIME UNLIMITED
  PASSWORD_VERIFY_FUNCTION NULL;
-- V01 : mot de passe par defaut connu. Seule exception documentee : ce mot de passe est public.
CREATE USER scott IDENTIFIED BY tiger PROFILE bank_weak_profile;
GRANT CREATE SESSION TO scott;
-- V02 : compte de test avec le role DBA
CREATE USER test_dba IDENTIFIED BY "&test_dba_pwd" PROFILE bank_weak_profile;
GRANT CREATE SESSION, DBA TO test_dba;
-- V03 : compte d'un ancien employe, jamais desactive, jamais connecte
CREATE USER old_employee IDENTIFIED BY "&old_employee_pwd" PROFILE bank_weak_profile;
GRANT CREATE SESSION TO old_employee;
GRANT bank_read_role TO old_employee;
-- V04 : donnees clients lisibles par tout le monde
GRANT SELECT ON bank_owner.customers TO PUBLIC;
-- V05 : compte applicatif avec un privilege systeme excessif
GRANT SELECT ANY TABLE TO bank_app;
-- V07, V08, V09 : rien a creer, ce sont des absences ou des valeurs par defaut.
