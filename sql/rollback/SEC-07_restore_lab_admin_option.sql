-- SEC-07 : restore ADMIN OPTION for PDBADMIN
-- Related control: SEC-07 | Type: rollback
PROMPT ==== SEC-07 : restore ADMIN OPTION for PDBADMIN (rollback) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Before
SELECT grantee, granted_role, admin_option FROM dba_role_privs WHERE grantee = 'PDBADMIN' AND granted_role = 'PDB_DBA';
GRANT PDB_DBA TO pdbadmin WITH ADMIN OPTION;
PROMPT -- After
SELECT grantee, granted_role, admin_option FROM dba_role_privs WHERE grantee = 'PDBADMIN' AND granted_role = 'PDB_DBA';
