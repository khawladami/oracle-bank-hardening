-- SEC-18 : audit_sys_operations = TRUE (needs restart)
-- Related control: SEC-18 | Type: hardening
PROMPT ==== SEC-18 : audit_sys_operations = TRUE (needs restart) (hardening) ====
ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'CDB$ROOT' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected CDB$ROOT');
  END IF;
END;
/
PROMPT -- Before
SELECT name, value FROM v$parameter WHERE name = 'audit_sys_operations';
ALTER SYSTEM SET audit_sys_operations = TRUE SCOPE = SPFILE;
PROMPT -- After (stored value, active after restart)
SELECT name, value FROM v$spparameter WHERE name = 'audit_sys_operations';
