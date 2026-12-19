# Test plan - Project 07 (Atlas Bank)

Tests are defined before being run. Each test has an objective, a tool, an expected result
and the evidence file. All tests run on the hardened lab unless stated otherwise.
Status: results from the real runs (Dec 2026).

## 1. Scope and environment

- Target: container `oracle-bank`, PDB `FREEPDB1`, Oracle AI Database 26ai Free 23.26.3.0.0.
- Accounts: BANK_APP, BANK_MANAGER (legitimate), TEST_DBA, OLD_EMPLOYEE (lab accounts), SEC_AUDITOR (read-only audit).
- Runner: PowerShell 5 and Python 3.13 (oracledb 26.2.0) on Windows 10.
- Entry criterion: `setup\ping.sql` prints READY and the hardening is applied (17 of 18 controls compliant).

## 2. Control audit tests

| ID | Objective | Tool | Expected | Result | Evidence |
|---|---|---|---|---|---|
| C-01 | Audit before hardening gives the reference state | `run_audit.py --out results\before` | 5 compliant, 1 to justify, 12 non-compliant | PASS | `results/before/` |
| C-02 | Audit after hardening | `run_audit.py --out results\after` | 17 compliant, 1 non-compliant (SEC-18) | PASS | `results/after/` |
| C-03 | No control regressed | `compare_before_after.py` | 12 improved, 0 regressed, 6 unchanged | PASS | `results/comparison/` |
| C-04 | Per-fix verification | `sql/tests/SEC-xx_verify.sql` via `run_tests.ps1` | one verification per hardening script | PASS | `results/tests/` |

## 3. Access tests (unauthorized access and privilege abuse)

| ID | Test | Expected | Result |
|---|---|---|---|
| T-P01..T-P04 | Permitted actions of BANK_APP and BANK_MANAGER | succeed | PASS (4 of 4) |
| T-N01..T-N07 | Forbidden actions (create user, read other schemas, write where read-only, ...) | refused with the expected ORA- code | PASS (7 of 7) |

Tool: `tests/run_access_tests.py`. Evidence: `results/tests/access_tests.txt`.
Note: T-N02 was refused with ORA-41900 (observed on this Oracle version); the expected code was corrected accordingly and the change is recorded in the journal.

## 4. Audit trail tests

| ID | Test | Expected | Result |
|---|---|---|---|
| A1 | Failed logins are recorded | each failed attempt in the unified audit trail (policy ORA_LOGON_FAILURES) | PASS |
| A2 | Administrative actions are recorded | CREATE/GRANT/REVOKE/DROP ROLE by SYS captured | PASS |
| A3 | Sensitive table reads are recorded | SELECT on BANK_OWNER objects by BANK_APP/BANK_MANAGER captured | PASS |

Tool: `tests/check_audit_trail.py`. Evidence: `results/tests/audit_trail_check.txt`.

## 5. Extra tests

| ID | Test | Expected | Result |
|---|---|---|---|
| E-01 | TEST_DBA tries to create a user | ORA-01031 | PASS |
| E-02 | Five wrong passwords, then the account | ORA-01017 x5, then ORA-28000 (locked) | PASS |
| E-03 | The 8 failed logons are in the audit trail | 8 of 8 found | PASS |
| E-04 | BANK_MANAGER tries to grant a privilege or a role | refused (ORA-01031 / ORA-01932) | PASS |
| E-05 | BANK_MANAGER reads SYS.USER$ | ORA-00942 | PASS |
| E-06 | Listener reachable only locally | LAN address refused, 127.0.0.1 reachable | PASS |
| E-07 | Lab state restored (TEST_DBA locked again, probe accounts dropped) | clean | PASS |

Tool: `tests/run_extra_tests.py`. Evidence: `results/tests/extra_tests.csv`, `extra_tests.txt`, `network_evidence.txt`.

## 6. Repeatability

| ID | Test | Expected | Result |
|---|---|---|---|
| R-01..R-03 | Three audit runs on the hardened lab, compared with `results/after` | identical verdicts and finding counts | PASS (`RESULT: IDENTICAL`) |

Tool: `tools/compare_runs.py`. Evidence: `results/repeatability/`.
Duration of one audit run: about 3 to 5 seconds.

## 7. Indicators checked by the tests

Defined in `docs/indicateurs.md` (K1 to K10): control coverage, compliance rate, critical/high
risks, test success rate, repeatability, rollback coverage, audit duration. The values come
from the runs above and are summarized in `results/comparison/summary.txt`.

## 8. Exit criteria

All tests PASS, no regression, one accepted residual finding (SEC-18, risk R-09), lab left in
the hardened state, no secret in the repository (`tools\check_secrets.ps1`).
