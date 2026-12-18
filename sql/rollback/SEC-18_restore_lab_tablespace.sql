-- SEC-18 : TDE rollback (nothing to restore)
-- Related control: SEC-18 | Type: rollback
PROMPT ==== SEC-18 : TDE rollback (nothing to restore) (rollback) ====
ALTER SESSION SET CONTAINER = FREEPDB1;
SELECT sys_context('USERENV','CON_NAME') AS current_container FROM dual;
BEGIN
  IF sys_context('USERENV','CON_NAME') <> 'FREEPDB1' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Wrong container, expected FREEPDB1');
  END IF;
END;
/
PROMPT -- Nothing was changed by SEC-18_encrypt_users_tablespace.sql, so nothing to restore.
SELECT tablespace_name, encrypted FROM dba_tablespaces WHERE tablespace_name = 'USERS';
