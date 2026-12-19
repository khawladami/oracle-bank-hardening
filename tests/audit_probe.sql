ALTER SESSION SET CONTAINER = FREEPDB1;
PROMPT ==== AUDIT PROBE : role creation, grant, revoke, drop (harmless) ====
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS current_container FROM dual;
SELECT TO_CHAR(SYSTIMESTAMP,'YYYY-MM-DD HH24:MI:SS') AS probe_time FROM dual;
CREATE ROLE audit_probe_role;
GRANT audit_probe_role TO bank_manager;
REVOKE audit_probe_role FROM bank_manager;
DROP ROLE audit_probe_role;
PROMPT ==== probe finished ====
