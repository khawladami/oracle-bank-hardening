#!/usr/bin/env python3
r"""Extra security tests required by the final checklist (ASCII only).
 
  E-01  TEST_DBA tries to create a user                  (checklist T-N02)
  E-02  repeated invalid passwords lock the account       (checklist T-N05)
  E-03  those failed logons are found in the audit trail  (indicator K6)
  E-04  BANK_MANAGER tries an unauthorized delegation     (checklist T-N06)
  E-05  BANK_MANAGER reads an unauthorized table          (checklist T-N04)
  E-06  port 1521 is not reachable from the LAN address   (checklist NET-11)
  E-07  the lab is back in its hardened state afterwards
 
It uses throw-away accounts and random passwords created at run time (nothing
is stored), unlocks TEST_DBA for a few seconds and locks it again in a
finally block. Administrative steps use SYSTEM in FREEPDB1 (password from
.env key ORACLE_PWD, never printed).
 
Writes   results/tests/extra_tests.csv, extra_tests.txt, network_evidence.txt
Run      .\.venv\Scripts\python.exe tests\run_extra_tests.py
"""
import csv
import os
import re
import secrets
import socket
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path
 
import oracledb
 
ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "results" / "tests"
CONTAINER = "oracle-bank"
PORT = 1521
DENIED_DELEGATION = ("ORA-01031", "ORA-01929", "ORA-41900", "ORA-01932")
 
 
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
    return None, None
 
 
def ora_code(exc):
    m = re.search(r"ORA-\d{5}", str(exc))
    return m.group(0) if m else "ERROR"
 
 
def new_password():
    # letters, digits and one capital: satisfies BANK_PWD_VERIFY (12+, digit, capital)
    return "Pb9" + secrets.token_hex(8)
 
 
def connect(env, user, password):
    return oracledb.connect(user=user, password=password, dsn=env["DB_DSN"])
 
 
def admin_connect(env):
    pw = env.get("ORACLE_PWD")
    if not pw:
        return None, "ORACLE_PWD not found in .env"
    try:
        conn = oracledb.connect(user="SYSTEM", password=pw, dsn=env["DB_DSN"])
    except oracledb.DatabaseError as exc:
        return None, "SYSTEM login failed: " + ora_code(exc)
    cur = conn.cursor()
    cur.execute("SELECT SYS_CONTEXT('USERENV','CON_NAME') FROM dual")
    con = cur.fetchone()[0]
    if con != "FREEPDB1":
        conn.close()
        return None, "wrong container " + str(con) + " (expected FREEPDB1)"
    return conn, "FREEPDB1"
 
 
def admin_run(conn, sql):
    cur = conn.cursor()
    cur.execute(sql)
 
 
def admin_try(conn, sql):
    try:
        admin_run(conn, sql)
    except oracledb.DatabaseError:
        pass
 
 
def admin_scalar(conn, sql):
    cur = conn.cursor()
    cur.execute(sql)
    row = cur.fetchone()
    return row[0] if row else None
 
 
# --------------------------------------------------------------------- tests
def e01_test_dba_create_user(env, admin, state):
    key, pw = find_password(env, "TEST_DBA")
    if pw is None:
        return "SKIPPED", "no TEST_DBA password key in .env"
    try:
        admin_run(admin, "ALTER USER test_dba ACCOUNT UNLOCK")
        try:
            conn = connect(env, "TEST_DBA", pw)
        except oracledb.DatabaseError as exc:
            code = ora_code(exc)
            if code == "ORA-01045":
                return "PASS", ("ORA-01045: login denied, TEST_DBA lost CREATE SESSION "
                                "together with the DBA role")
            return "FAIL", "cannot evaluate, login failed with " + code
        cur = conn.cursor()
        try:
            cur.execute('CREATE USER e01_probe IDENTIFIED BY "%s"' % new_password())
        except oracledb.DatabaseError as exc:
            conn.close()
            code = ora_code(exc)
            return ("PASS" if code == "ORA-01031" else "FAIL"), code
        conn.close()
        admin_try(admin, "DROP USER e01_probe CASCADE")
        return "FAIL", "CREATE USER succeeded (should be refused)"
    finally:
        admin_try(admin, "ALTER USER test_dba ACCOUNT LOCK")
 
 
def e02_lockout(env, admin, state):
    name = "LP" + secrets.token_hex(3).upper()
    good, bad = new_password(), new_password()
    state["probe_user"] = name
    admin_run(admin, 'CREATE USER %s IDENTIFIED BY "%s" PROFILE bank_profile' % (name, good))
    try:
        admin_run(admin, "GRANT CREATE SESSION TO " + name)
        try:
            connect(env, name, good).close()
            sanity = "valid login OK"
        except oracledb.DatabaseError as exc:
            return "FAIL", "valid login failed with " + ora_code(exc)
        codes = []
        for _ in range(7):
            try:
                connect(env, name, bad).close()
                codes.append("LOGIN-OK")
            except oracledb.DatabaseError as exc:
                codes.append(ora_code(exc))
        launched = 7
        try:
            connect(env, name, good).close()
            after = "login succeeded"
        except oracledb.DatabaseError as exc:
            after = ora_code(exc)
            launched += 1
        state["probe_failures"] = launched
        status = admin_scalar(admin, "SELECT account_status FROM dba_users WHERE username = '%s'" % name)
        limit = admin_scalar(admin, "SELECT limit FROM dba_profiles WHERE profile = 'BANK_PROFILE' "
                                    "AND resource_name = 'FAILED_LOGIN_ATTEMPTS'")
        lim = int(limit) if str(limit).isdigit() else 999
        at = codes.index("ORA-28000") + 1 if "ORA-28000" in codes else None
        ok = (at is not None and at <= lim + 1 and after == "ORA-28000"
              and str(status).startswith("LOCKED"))
        obs = ("%s; wrong passwords -> %s; correct password after lock -> %s; "
               "status %s; FAILED_LOGIN_ATTEMPTS %s" % (sanity, ",".join(codes), after, status, limit))
        return ("PASS" if ok else "FAIL"), obs
    finally:
        admin_try(admin, "DROP USER %s CASCADE" % name)
 
 
def e03_audit_trace(env, admin, state):
    name, expected = state.get("probe_user"), state.get("probe_failures")
    if not name or not expected:
        return "SKIPPED", "E-02 did not run"
    key, pw = find_password(env, "SEC_AUDITOR")
    if pw is None:
        return "SKIPPED", "no SEC_AUDITOR password in .env"
    conn = connect(env, "SEC_AUDITOR", pw)
    cur = conn.cursor()
    count = 0
    deadline = time.time() + 90
    while True:
        cur.execute("SELECT COUNT(*) FROM unified_audit_trail WHERE dbusername = :u "
                    "AND action_name = 'LOGON' AND return_code <> 0", u=name)
        count = cur.fetchone()[0]
        if count >= expected or time.time() > deadline:
            break
        time.sleep(5)
    cur.execute("SELECT DISTINCT return_code, unified_audit_policies FROM unified_audit_trail "
                "WHERE dbusername = :u AND action_name = 'LOGON' AND return_code <> 0 "
                "ORDER BY return_code", u=name)
    detail = "; ".join("rc=%s policy=%s" % (r[0], r[1]) for r in cur.fetchall())
    conn.close()
    obs = "found %d of %d failed logons for %s | %s" % (count, expected, name, detail)
    return ("PASS" if count >= expected else "FAIL"), obs
 
 
def e04_delegation(env, admin, state):
    key, pw = find_password(env, "BANK_MANAGER")
    if pw is None:
        return "SKIPPED", "no BANK_MANAGER password key in .env"
    try:
        conn = connect(env, "BANK_MANAGER", pw)
    except oracledb.DatabaseError as exc:
        return "FAIL", "login failed: " + ora_code(exc)
    cur = conn.cursor()
    attempts = ("GRANT SELECT ON bank_owner.customers TO bank_app",
                "GRANT bank_read_role TO bank_app")
    codes, ok = [], True
    for sql in attempts:
        try:
            cur.execute(sql)
            codes.append("GRANTED")
            ok = False
        except oracledb.DatabaseError as exc:
            code = ora_code(exc)
            codes.append(code)
            if code not in DENIED_DELEGATION:
                ok = False
    conn.close()
    if "GRANTED" in codes:
        admin_try(admin, "REVOKE SELECT ON bank_owner.customers FROM bank_app")
        admin_try(admin, "REVOKE bank_read_role FROM bank_app")
    return ("PASS" if ok else "FAIL"), "object grant -> %s; role grant -> %s" % (codes[0], codes[1])
 
 
def e05_unauthorized_table(env, admin, state):
    key, pw = find_password(env, "BANK_MANAGER")
    if pw is None:
        return "SKIPPED", "no BANK_MANAGER password key in .env"
    try:
        conn = connect(env, "BANK_MANAGER", pw)
    except oracledb.DatabaseError as exc:
        return "FAIL", "login failed: " + ora_code(exc)
    cur = conn.cursor()
    try:
        cur.execute("SELECT COUNT(*) FROM sys.user$")
        conn.close()
        return "FAIL", "query succeeded (should be refused)"
    except oracledb.DatabaseError as exc:
        conn.close()
        code = ora_code(exc)
        return ("PASS" if code == "ORA-00942" else "FAIL"), code
 
 
def lan_address():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("192.0.2.1", 9))
        return s.getsockname()[0]
    except OSError:
        return None
    finally:
        s.close()
 
 
def tcp_open(host, port, timeout=3):
    try:
        with socket.create_connection((host, port), timeout=timeout):
            return True
    except OSError:
        return False
 
 
def e06_network(env, admin, state):
    ip = lan_address()
    if not ip or ip.startswith("127."):
        return "SKIPPED", "no LAN address found on this machine"
    masked = ".".join(ip.split(".")[:2]) + ".x.x"
    local = tcp_open("127.0.0.1", PORT)
    lan = tcp_open(ip, PORT)
    obs = "127.0.0.1:%d %s; LAN address %s:%d %s" % (
        PORT, "reachable" if local else "NOT reachable", masked, PORT,
        "reachable" if lan else "not reachable")
    return ("PASS" if local and not lan else "FAIL"), obs
 
 
def e07_state(env, admin, state):
    problems = []
    status = admin_scalar(admin, "SELECT account_status FROM dba_users WHERE username = 'TEST_DBA'")
    if not str(status).startswith("LOCKED"):
        problems.append("TEST_DBA is " + str(status))
    cur = admin.cursor()
    cur.execute("SELECT username FROM dba_users WHERE username = 'E01_PROBE' "
                "OR REGEXP_LIKE(username, '^LP[0-9A-F]{6}$')")
    left = [r[0] for r in cur.fetchall()]
    if left:
        problems.append("probe accounts left: " + ",".join(left))
    n = admin_scalar(admin, "SELECT COUNT(*) FROM dba_tab_privs WHERE grantee = 'BANK_APP'")
    if n:
        problems.append("BANK_APP has %s direct object grants" % n)
    obs = "; ".join(problems) if problems else "TEST_DBA LOCKED, no probe account left, BANK_APP has no direct grant"
    return ("FAIL" if problems else "PASS"), obs
 
 
TESTS = [
    ("E-01", "T-N02", "TEST_DBA", "creates a user after DBA was revoked", "ORA-01031 or ORA-01045", e01_test_dba_create_user),
    ("E-02", "T-N05", "(probe account)", "account locks after repeated invalid passwords", "ORA-28000 and LOCKED(TIMED)", e02_lockout),
    ("E-03", "audit / K6", "SEC_AUDITOR", "failed logons of E-02 are in UNIFIED_AUDIT_TRAIL", "every attempt recorded", e03_audit_trace),
    ("E-04", "T-N06", "BANK_MANAGER", "grants a privilege or role to BANK_APP", "ORA-01031 / ORA-01929 / ORA-41900 / ORA-01932", e04_delegation),
    ("E-05", "T-N04", "BANK_MANAGER", "reads SYS.USER$ (unauthorized table)", "ORA-00942", e05_unauthorized_table),
    ("E-06", "NET-11", "(network)", "port 1521 from the LAN address", "refused", e06_network),
    ("E-07", "state", "SYSTEM", "lab left in its hardened state", "no residue", e07_state),
]
 
NEEDS_ADMIN = ("E-01", "E-02", "E-03", "E-04", "E-07")
 
 
# ------------------------------------------------------------ network evidence
def sh(cmd, timeout=60):
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8",
                           errors="replace", timeout=timeout)
        return ((r.stdout or "") + (r.stderr or "")).strip()
    except (OSError, subprocess.SubprocessError) as exc:
        return "ERROR: " + str(exc)
 
 
def collect_network_evidence():
    ports_fmt = "{{json .NetworkSettings.Ports}}"
    bind_fmt = "{{json .HostConfig.PortBindings}}"
    net = sh(["netstat", "-ano"])
    net = "\n".join(l for l in net.splitlines() if ":%d" % PORT in l) or "(no line with :%d)" % PORT
    parts = [
        ("NET-01/03 listener status (lsnrctl status)", sh(["docker", "exec", CONTAINER, "lsnrctl", "status"])),
        ("NET-03 registered services (lsnrctl services)", sh(["docker", "exec", CONTAINER, "lsnrctl", "services"])),
        ("NET-02/06 docker port", sh(["docker", "port", CONTAINER])),
        ("NET-06 docker inspect, published ports only", sh(["docker", "inspect", CONTAINER, "--format", ports_fmt])),
        ("NET-06 docker inspect, host port bindings only", sh(["docker", "inspect", CONTAINER, "--format", bind_fmt])),
        ("NET-02 Windows sockets on port %d (netstat -ano)" % PORT, net),
        ("NET-07 Windows firewall profiles (netsh)", sh(["netsh", "advfirewall", "show", "allprofiles", "state"])),
    ]
    lines = ["Network evidence collected " + datetime.now().isoformat(timespec="seconds"),
             "(only listener, port and firewall information; no environment variables)", ""]
    for title, text in parts:
        lines += ["=" * 70, title, "=" * 70, text, ""]
    (OUT / "network_evidence.txt").write_text("\n".join(lines), encoding="utf-8")
 
 
def main():
    env = load_env()
    if not env.get("DB_DSN"):
        print("DB_DSN not found in .env")
        return 2
    OUT.mkdir(parents=True, exist_ok=True)
    admin, note = admin_connect(env)
    print("Administrative connection:", note)
    state, rows = {}, []
    for tid, chk, acct, what, expected, fn in TESTS:
        if tid in NEEDS_ADMIN and admin is None:
            verdict, observed = "SKIPPED", note
        else:
            try:
                verdict, observed = fn(env, admin, state)
            except oracledb.DatabaseError as exc:
                verdict, observed = "FAIL", "unexpected error " + ora_code(exc)
        stamp = datetime.now().isoformat(timespec="seconds")
        rows.append([tid, chk, acct, what, expected, observed, verdict, stamp])
        print("%-5s %-11s %-8s %s | %s" % (tid, chk, verdict, what, observed))
    if admin is not None:
        admin.close()
    collect_network_evidence()
    with open(OUT / "extra_tests.csv", "w", newline="", encoding="utf-8-sig") as fh:
        w = csv.writer(fh)
        w.writerow(["test_id", "checklist_ref", "account", "check", "expected",
                    "observed", "verdict", "time"])
        w.writerows(rows)
    npass = sum(1 for r in rows if r[6] == "PASS")
    nfail = sum(1 for r in rows if r[6] == "FAIL")
    nskip = sum(1 for r in rows if r[6] == "SKIPPED")
    lines = ["Extra security tests on the hardened database",
             "%d passed, %d failed, %d skipped, %d total" % (npass, nfail, nskip, len(rows)), ""]
    lines += ["%-5s %-11s %-8s %s | %s" % (r[0], r[1], r[6], r[3], r[5]) for r in rows]
    (OUT / "extra_tests.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n%d passed, %d failed, %d skipped. Results in results\\tests." % (npass, nfail, nskip))
    return 1 if nfail or nskip else 0
 
 
if __name__ == "__main__":
    sys.exit(main())
