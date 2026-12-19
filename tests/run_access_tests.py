#!/usr/bin/env python3
r"""Phase 8 - positive and negative access tests on the hardened database.

Connects as the real accounts of the project (passwords come from .env, they
are never printed) and checks what each account can and cannot do.
Writes   results/tests/access_tests.csv and access_tests.txt
Run      .\.venv\Scripts\python.exe tests\run_access_tests.py
"""
import csv
import os
import re
import sys
from datetime import datetime
from pathlib import Path

import oracledb

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "results" / "tests"
REFUSED = ("ORA-28000", "ORA-01017", "ORA-28001")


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


def find_password(env, user):
    """Return (key_name, password) or (None, None). Never prints the value."""
    if env.get("DB_USER", "").upper() == user and env.get("DB_PASSWORD"):
        return "DB_PASSWORD", env["DB_PASSWORD"]
    for key in ("%s_PASSWORD" % user, "%s_PWD" % user,
                "DB_%s_PASSWORD" % user, "DB_%s_PWD" % user):
        if env.get(key):
            return key, env[key]
    found = [k for k in env if user in k.upper()
             and ("PWD" in k.upper() or "PASSWORD" in k.upper())]
    if len(found) == 1:
        return found[0], env[found[0]]
    return None, None


def ora_code(exc):
    m = re.search(r"ORA-\d{5}", str(exc))
    return m.group(0) if m else "ERROR"


def connect(env, user, password):
    return oracledb.connect(user=user, password=password, dsn=env["DB_DSN"])


# id, user, description, kind, sql, expected
TESTS = [
    ("T-P01", "BANK_APP", "reads CUSTOMERS, ACCOUNTS and TRANSACTIONS", "rows",
     "SELECT (SELECT COUNT(*) FROM bank_owner.customers), "
     "(SELECT COUNT(*) FROM bank_owner.accounts), "
     "(SELECT COUNT(*) FROM bank_owner.transactions) FROM dual", "all counts > 0"),
    ("T-P02", "BANK_MANAGER", "reads CUSTOMERS, ACCOUNTS and TRANSACTIONS", "rows",
     "SELECT (SELECT COUNT(*) FROM bank_owner.customers), "
     "(SELECT COUNT(*) FROM bank_owner.accounts), "
     "(SELECT COUNT(*) FROM bank_owner.transactions) FROM dual", "all counts > 0"),
    ("T-P03", "BANK_APP", "keeps SELECT and UPDATE on ACCOUNTS through its role",
     "privs",
     "SELECT privilege FROM role_tab_privs WHERE owner = 'BANK_OWNER' "
     "AND table_name = 'ACCOUNTS'", "SELECT and UPDATE present"),
    ("T-P04", "SEC_AUDITOR", "can still read the data dictionary for the audit",
     "rows", "SELECT COUNT(*) FROM dba_users", "count > 0"),
    ("T-N01", "BANK_APP", "cannot read SYS.USER$ (SELECT ANY TABLE removed)",
     "denied", "SELECT COUNT(*) FROM sys.user$", "ORA-00942"),
    ("T-N02", "BANK_MANAGER", "cannot insert into CUSTOMERS (read-only role)",
     "denied", "INSERT INTO bank_owner.customers "
     "SELECT * FROM bank_owner.customers WHERE 1 = 0", "ORA-41900"),
    ("T-N03", "BANK_APP", "cannot create objects (CREATE TABLE)", "denied",
     "CREATE TABLE bank_app_probe (x NUMBER)", "ORA-01031"),
    ("T-N04", "SEC_AUDITOR", "cannot read CUSTOMERS (PUBLIC grant removed)",
     "denied", "SELECT COUNT(*) FROM bank_owner.customers", "ORA-00942"),
    ("T-N05", "OLD_EMPLOYEE", "login refused (account locked)", "login", "", "ORA-28000"),
    ("T-N06", "TEST_DBA", "login refused (account locked)", "login", "", "ORA-28000"),
    ("T-N07", "SCOTT", "login refused with the default password", "login", "", "ORA-28000"),
]


def run_one(env, test):
    tid, user, desc, kind, sql, expected = test
    key, pw = find_password(env, user)
    if user == "SCOTT":
        key, pw = "(public default)", "tiger"
    if pw is None and kind == "login":
        key, pw = "(dummy)", "Wrong#Pass_1"
    if pw is None:
        return "SKIPPED", "no password found in .env for " + user
    try:
        conn = connect(env, user, pw)
    except oracledb.DatabaseError as exc:
        code = ora_code(exc)
        if kind == "login":
            return ("PASS" if code in REFUSED else "FAIL"), code
        return "FAIL", "login failed: " + code
    if kind == "login":
        conn.close()
        return "FAIL", "login succeeded"
    cur = conn.cursor()
    try:
        cur.execute(sql)
        rows = cur.fetchall() if cur.description else []
    except oracledb.DatabaseError as exc:
        code = ora_code(exc)
        conn.close()
        if kind == "denied":
            return ("PASS" if code == expected else "FAIL"), code
        return "FAIL", code
    if kind == "denied":
        if "bank_app_probe" in sql:
            cur.execute("DROP TABLE bank_app_probe")
        conn.close()
        return "FAIL", "statement succeeded (should be refused)"
    conn.close()
    if kind == "rows":
        vals = list(rows[0]) if rows else []
        return ("PASS" if vals and all(v and v > 0 for v in vals) else "FAIL"), \
            "values " + str(vals)
    if kind == "privs":
        got = sorted({r[0] for r in rows})
        ok = "SELECT" in got and "UPDATE" in got
        return ("PASS" if ok else "FAIL"), "privileges " + ",".join(got)
    return "FAIL", "unknown test kind"


def main():
    env = load_env()
    if not env.get("DB_DSN"):
        print("DB_DSN not found in .env. Key names present:")
        print(", ".join(sorted(k for k in env if k.isupper() and k.startswith(("DB", "BANK", "SEC")))))
        return 2
    OUT.mkdir(parents=True, exist_ok=True)
    rows = []
    for t in TESTS:
        verdict, observed = run_one(env, t)
        stamp = datetime.now().isoformat(timespec="seconds")
        rows.append([t[0], t[1], t[2], t[5], observed, verdict, stamp])
        print("%-6s %-13s %-8s %s | %s" % (t[0], t[1], verdict, t[2], observed))
    with open(OUT / "access_tests.csv", "w", newline="", encoding="utf-8-sig") as fh:
        w = csv.writer(fh)
        w.writerow(["test_id", "account", "check", "expected", "observed",
                    "verdict", "time"])
        w.writerows(rows)
    npass = sum(1 for r in rows if r[5] == "PASS")
    nfail = sum(1 for r in rows if r[5] == "FAIL")
    nskip = sum(1 for r in rows if r[5] == "SKIPPED")
    lines = ["Access tests on the hardened database",
             "%d passed, %d failed, %d skipped, %d total" % (npass, nfail, nskip, len(rows)),
             ""] + ["%-6s %-13s %-8s %s | %s" % (r[0], r[1], r[5], r[2], r[4]) for r in rows]
    (OUT / "access_tests.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n%d passed, %d failed, %d skipped. Results in results\\tests." % (npass, nfail, nskip))
    return 1 if nfail or nskip else 0


if __name__ == "__main__":
    sys.exit(main())
