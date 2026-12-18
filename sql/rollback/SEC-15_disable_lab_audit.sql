-- SEC-15 : disable lab audit policies
-- Related control: SEC-15 | Type: rollback
PROMPT ==== SEC-15 : disable lab audit policies (rollback) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Before
SELECT policy_name FROM audit_unified_enabled_policies ORDER BY policy_name;
DECLARE
  n NUMBER;
BEGIN
  FOR r IN (SELECT column_value AS p FROM TABLE(sys.odcivarchar2list('BANK_OWNER_OBJECTS_POL','ORA_LOGON_FAILURES','ORA_SECURECONFIG','ORA_ACCOUNT_MGMT'))) LOOP
    SELECT COUNT(*) INTO n FROM audit_unified_enabled_policies WHERE policy_name = r.p;
    IF n > 0 THEN
      EXECUTE IMMEDIATE 'NOAUDIT POLICY ' || r.p;
    END IF;
  END LOOP;
  SELECT COUNT(*) INTO n FROM audit_unified_policies WHERE policy_name = 'BANK_OWNER_OBJECTS_POL';
  IF n > 0 THEN
    EXECUTE IMMEDIATE 'DROP AUDIT POLICY bank_owner_objects_pol';
  END IF;
END;
/
PROMPT -- After
SELECT policy_name FROM audit_unified_enabled_policies ORDER BY policy_name;
