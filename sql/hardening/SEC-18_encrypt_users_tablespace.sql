-- SEC-18 : TDE for USERS tablespace (NOT APPLIED: residual risk R-09)
-- Related control: SEC-18 | Type: hardening
PROMPT ==== SEC-18 : TDE for USERS tablespace (NOT APPLIED: residual risk R-09) (hardening) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Current state only. TDE needs a wallet and a master key; not applied in this lab.
SELECT tablespace_name, encrypted FROM dba_tablespaces WHERE tablespace_name = 'USERS';
PROMPT -- Residual risk R-09 documented in docs/remediation_plan.csv
