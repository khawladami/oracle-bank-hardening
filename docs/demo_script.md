# Five-minute demonstration script

Scenario: TEST_DBA, a forgotten test account, holds the DBA role. The audit finds it (SEC-04),
the correction removes it, an attack with that account fails, and the audit trail shows the attempt.

## Before the defense (do this twice, with a timer)

1. Docker Desktop running, `docker compose up -d`, `.\setup\run_sql.ps1 setup\ping.sql` prints READY.
2. New PowerShell window, then:
   `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force`
   `cd C:\Users\KH\oracle-bank-hardening`
   `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8`
   `$d = "$env:TEMP\demo_audit"`
3. The lab must be hardened (17 of 18). Never use `results\before` or `results\after` as output folder.
4. Keep these open as a backup: the slides, `results\comparison\summary.txt`, the screenshots in docs\evidence.
5. Never show `.env`. No password appears in any command below.

## Timeline

| Time | What you say | What you run |
|---|---|---|
| 0:00-0:45 | "Before hardening, 5 of 18 controls were compliant. SEC-04 is critical: a test account holds the DBA role." | `Select-String "SEC-04" results\before\controls.csv` |
| 0:45-1:30 | "The audit is a read-only script. I recreate the situation by rolling back this one correction, then I run the control." | `.\setup\run_sql.ps1 sql\rollback\SEC-04_restore_lab_dba.sql` then `.\.venv\Scripts\python.exe audit\run_audit.py --only SEC-04 --out $d` (expect NON_CONFORME) |
| 1:30-2:15 | "Each finding is scored likelihood x impact. SEC-04 is in the remediation plan with its hardening script and its rollback." | `Select-String "SEC-04" docs\risk_assessment_matrix.csv, docs\remediation_plan.csv` |
| 2:15-3:00 | "I apply the correction. One script, one control, a message before and after." | `.\setup\run_sql.ps1 sql\hardening\SEC-04_revoke_dba.sql` |
| 3:00-3:45 | "Now the attack: the test account tries to create a user." | `.\.venv\Scripts\python.exe tests\run_extra_tests.py` and point at E-01 (ORA-01031) and E-02 (lockout) |
| 3:45-4:20 | "Oracle refuses, and the audit trail has recorded the failed logons." | point at E-03: "found 8 of 8 failed logons", policy ORA_LOGON_FAILURES |
| 4:20-5:00 | "I run the control again: compliant. Result for the whole database: 27.8 % to 94.4 %." | `.\.venv\Scripts\python.exe audit\run_audit.py --only SEC-04 --out $d` (expect CONFORME), then `Get-Content results\comparison\summary.txt` |

## After the demo

- `git status` must show no change in `results\before` or `results\after`. If `results\tests` changed
  (the extra tests rewrite their files), run `git restore results` to keep the committed evidence.
- The lab is hardened again after step 2:15. Check with `.\.venv\Scripts\python.exe audit\run_audit.py --out $d`:
  it must end with 17 compliant, 1 non-compliant (SEC-18).

## If something fails live

- Do not debug in front of the jury. Say "the lab needs a restart, here is the recorded evidence" and show
  `results\comparison\summary.txt`, `results\tests\extra_tests.txt` and the before/after slide.
- Transition from the slides: slide "Live demo" (the incident), then back to "Limits" after the demo.
