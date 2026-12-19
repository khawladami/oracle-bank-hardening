#!/usr/bin/env python3
r"""Phase 8 - check that the unified audit trail recorded the test events.

Reads the last 3 hours of UNIFIED_AUDIT_TRAIL as SEC_AUDITOR and checks:
  A1 failed logins of OLD_EMPLOYEE, TEST_DBA and SCOTT
  A2 CREATE ROLE / GRANT / REVOKE / DROP ROLE of the probe (tests/audit_probe.sql)
  A3 SELECT on BANK_OWNER objects by BANK_APP and BANK_MANAGER
Audit records are written with a delay, so the script retries for 3 minutes.
Writes   results/tests/audit_trail_check.txt
Run      .\.venv\Scripts\python.exe tests\check_audit_trail.py
"""
import os
import sys
import time
from pathlib import Path

import oracledb

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "results" / "tests"
WINDOW = "SYSTIMESTAMP - INTERVAL '3' HOUR"
COLS = ("TO_CHAR(event_timestamp, 'YYYY-MM-DD HH24:MI:SS'), dbusername, "
        "action_name, return_code, object_schema, object_name, "
        "unified_audit_policies")

Q_FAIL = ("SELECT " + COLS + " FROM unified_audit_trail WHERE action_name = 'LOGON' "
          "AND return_code <> 0 AND dbusername IN ('OLD_EMPLOYEE','TEST_DBA','SCOTT') "
          "AND event_timestamp >= " + WINDOW + " ORDER BY event_timestamp")
Q_DDL = ("SELECT " + COLS + " FROM unified_audit_trail WHERE action_name IN "
         "('CREATE ROLE','GRANT','REVOKE','DROP ROLE') "
         "AND UPPER(sql_text) LIKE '%AUDIT_PROBE_ROLE%' "
         "AND event_timestamp >= " + WINDOW + " ORDER BY event_timestamp")
Q_OBJ = ("SELECT " + COLS + " FROM unified_audit_trail WHERE action_name = 'SELECT' "
         "AND object_schema = 'BANK_OWNER' AND dbusername IN ('BANK_APP','BANK_MANAGER') "
         "AND event_timestamp >= " + WINDOW + " ORDER BY event_timestamp")


def load_env():
    env = dict(os.environ)
    p = ROOT / ".env"
    if p.exists():
        for line in p.read_text(encoding="utf-8-sig").splitlines():
            line = line.strip()
            if line and not line.startswith("#") and "=" in line:
                k, v = line.split("=", 1)
                env[k.strip()] = v.strip().strip('"').strip("'")
    return env


def fetch(cur, sql):
    cur.execute(sql)
    return cur.fetchall()


def evaluate(cur):
    fail = fetch(cur, Q_FAIL)
    ddl = fetch(cur, Q_DDL)
    obj = fetch(cur, Q_OBJ)
    users_f = {r[1] for r in fail}
    acts = {r[2] for r in ddl}
    users_o = {r[1] for r in obj}
    checks = [
        ("A1", "failed logins recorded for OLD_EMPLOYEE, TEST_DBA, SCOTT",
         {"OLD_EMPLOYEE", "TEST_DBA", "SCOTT"} <= users_f,
         "seen: " + ", ".join(sorted(users_f)) if users_f else "nothing recorded", fail),
        ("A2", "CREATE ROLE, GRANT, REVOKE and DROP ROLE recorded",
         {"CREATE ROLE", "GRANT", "REVOKE", "DROP ROLE"} <= acts,
         "seen: " + ", ".join(sorted(acts)) if acts else "nothing recorded", ddl),
        ("A3", "SELECT on BANK_OWNER objects recorded for BANK_APP and BANK_MANAGER",
         {"BANK_APP", "BANK_MANAGER"} <= users_o,
         "seen: " + ", ".join(sorted(users_o)) if users_o else "nothing recorded", obj),
    ]
    return checks


def main():
    env = load_env()
    for k in ("DB_USER", "DB_PASSWORD", "DB_DSN"):
        if not env.get(k):
            print("Missing %s in .env (key names only, no values shown)." % k)
            return 2
    conn = oracledb.connect(user=env["DB_USER"], password=env["DB_PASSWORD"],
                            dsn=env["DB_DSN"])
    cur = conn.cursor()
    checks = []
    for attempt in range(1, 10):
        checks = evaluate(cur)
        if all(c[2] for c in checks):
            break
        if attempt < 9:
            print("Attempt %d: not everything is recorded yet, waiting 20 s..." % attempt)
            time.sleep(20)
    lines = ["Unified audit trail check (last 3 hours)", ""]
    for cid, label, ok, seen, rows in checks:
        lines.append("%s  %s  %s" % (cid, "PASS" if ok else "FAIL", label))
        lines.append("      " + seen)
        for r in rows[-12:]:
            lines.append("      %s | user=%s | %s | rc=%s | %s.%s | %s" % (
                r[0], r[1], r[2], r[3], r[4] or "-", r[5] or "-", r[6] or "-"))
        lines.append("")
    text = "\n".join(lines)
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "audit_trail_check.txt").write_text(text, encoding="utf-8")
    print(text)
    conn.close()
    return 0 if all(c[2] for c in checks) else 1


if __name__ == "__main__":
    sys.exit(main())
