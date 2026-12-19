# Oracle Database Security Auditing and Hardening - Atlas Bank (Project 07)

Security audit and hardening of an Oracle database for a fictional retail bank (Atlas Bank).
The project audits the database against a documented baseline of 18 controls, ranks the
findings by risk, applies reversible corrections, re-runs the same audit and proves the
improvement with tests.

Course: Oracle Database Administration, Master SIIA, Faculte Polydisciplinaire de Khouribga.
Author: Khawla Dami (individual project). Supervisor: Youness Khourdifi. Academic year 2026-2027.

## Results at a glance

| Indicator | Before | After |
|---|---|---|
| Compliant controls | 5 of 18 (27.8 %) | 17 of 18 (94.4 %) |
| Findings | 25 violations + 1 item to justify | 1 violation (SEC-18, accepted residual risk R-09) |
| Critical / high risks | 3 / 3 | 0 / 0 (assessed residual risk) |
| Access tests | - | 11 of 11 PASS, extra tests 7 of 7 PASS |
| Repeatability | - | 3 runs, identical to the reference "after" audit |

The only remaining finding is transparent data encryption (TDE) of the USERS tablespace:
it needs a wallet and a master key, which is outside the scope of the lab. It is documented
as an accepted residual risk.

## Approach

```
Security baseline -> Audit (SQL + Python) -> Findings -> Risk matrix -> Remediation plan
      -> Hardening scripts (+ rollback) -> Re-audit -> Before/after comparison -> Tests
```

## Prerequisites

| Component | Version used |
|---|---|
| Windows 10 Pro (10.0.19045), PowerShell 5 | Docker Desktop with at least 4 GB RAM |
| Docker / Compose | 28.4.0 / v2.39.4-desktop.1 |
| Oracle AI Database 26ai Free | 23.26.3.0.0, image `gvenzl/oracle-free` pinned by digest |
| SQLcl + Java | 26.3.2.0 + Temurin 21.0.13.1 |
| Python | 3.13.9, `oracledb` 26.2.0, `python-dotenv` (see `requirements.txt`) |
| Git | 2.56.1 |

Only one Oracle container may use port 1521 at a time. Stop any other Oracle container first
(for example `docker stop oracle-free`).

## Installation

```powershell
git clone https://github.com/khawladami/oracle-bank-hardening.git
cd oracle-bank-hardening
python -m pip install -r requirements.txt
Copy-Item .env.example .env        # then edit .env: set strong passwords, never commit it
docker compose up -d
docker logs -f oracle-bank         # wait for "DATABASE IS READY TO USE!" (1-2 minutes)
.\setup\run_sql.ps1 setup\ping.sql # must print READY
```

`.env` keys: `ORACLE_PWD`, `DB_USER`, `DB_PASSWORD`, `DB_DSN`, `BANK_APP_PWD`,
`BANK_MANAGER_PWD`, `TEST_DBA_PWD`, `OLD_EMPLOYEE_PWD`. The listener is published on
`127.0.0.1:1521` only.

## Execution order

1. **Build the vulnerable lab** (read-only audit account, bank schema, test data, accounts,
   injected weaknesses), then verify it:

   ```powershell
   .\setup\run_sql.ps1 setup\01_create_audit_account.sql
   .\setup\run_sql.ps1 setup\02_create_bank_schema.sql
   .\setup\run_sql.ps1 setup\03_load_test_data.sql
   .\setup\run_sql.ps1 setup\04_create_legit_accounts.sql
   .\setup\run_sql.ps1 setup\05_inject_vulnerabilities.sql
   .\setup\run_sql.ps1 setup\99_verify_env.sql
   ```

2. **Audit before hardening** (reference state, do not overwrite once committed):

   ```powershell
   python audit\run_audit.py --out results\before
   ```

3. **Apply the hardening** (SEC-03, 04, 09, 06, 10, 15, 01, 07, 18, then container restart):

   ```powershell
   .\tools\apply_hardening.ps1
   .\setup\run_sql.ps1 setup\ping.sql     # wait for READY after the restart
   ```

4. **Audit after hardening and compare**:

   ```powershell
   python audit\run_audit.py --out results\after
   .\tools\compare_status.ps1
   python tools\compare_before_after.py
   ```

5. **Tests**:

   ```powershell
   .\tools\run_tests.ps1                  # per-control verification + access tests + audit trail
   python tests\run_extra_tests.py        # extra tests E-01..E-07 + network evidence
   ```

6. **Repeatability** (three runs compared with the reference):

   ```powershell
   python audit\run_audit.py --out results\repeatability\run_01
   python audit\run_audit.py --out results\repeatability\run_02
   python audit\run_audit.py --out results\repeatability\run_03
   python tools\compare_runs.py           # expected: RESULT: IDENTICAL
   ```

## Reset and rollback

| Goal | Command |
|---|---|
| Undo all hardening (back to the vulnerable lab) | `.\tools\rollback_all.ps1` |
| Rebuild the lab from scratch | `.\setup\reset_env.ps1`, then repeat step 1 |

Each hardening script has a matching rollback script in `sql\rollback`. `apply_hardening.ps1`
is not idempotent: roll back before applying again. Steps 2 and 4 write into the folders that
hold the committed reference results: when replaying the project, use a different `--out`
folder (for example `results\replay`) so that the frozen evidence is kept.

## Expected results

- Audit before: 5 compliant, 1 to justify, 12 non-compliant (27.8 %).
- Audit after: 17 compliant, 0 to justify, 1 non-compliant, SEC-18 (94.4 %).
- 12 controls improved (SEC-01, 02, 03, 04, 06, 07, 09, 10, 11, 12, 14, 15), 0 regressed, 6 unchanged.
- Access tests T-P01..T-P04 and T-N01..T-N07: all PASS. Audit trail A1..A3: all PASS.
- Extra tests E-01..E-07: all PASS, `results/tests/extra_tests.csv`.
- Repeatability: `compare_runs.py` prints `RESULT: IDENTICAL`.

## Repository structure

```
audit/       Baseline (baseline.md), controls catalogue (controls.json), SQL checks (sql/SEC-xx.sql), run_audit.py
setup/       Lab creation, verification and reset scripts, run_sql.ps1 helper
sql/         hardening/, rollback/ and tests/ (one verification script per fix)
tools/       apply_hardening, rollback_all, run_tests, comparison tools, check_secrets, make_charts
tests/       Access tests, audit-trail check, extra tests
results/     before/, after/, comparison/, repeatability/, tests/
docs/        Requirements, client brief, indicators, risk matrix, remediation plan, test plan, journal, report, evidence
```

## Documents

| Deliverable | File |
|---|---|
| Security baseline (18 controls) | `docs/security_baseline.md`, `audit/baseline.md` |
| Risk matrix | `docs/risk_assessment_matrix.csv` |
| Remediation plan | `docs/remediation_plan.csv` |
| Test plan | `docs/test_plan.md` |
| Indicators | `docs/indicateurs.md` |
| Before/after | `results/comparison/` (`before_after.csv`, `summary.txt`, `compliance_chart.png`, `risk_chart.png`) |
| Network evidence | `results/tests/network_evidence.txt` |
| Technical report and slides | `docs/` |

## Security notes

- No password, key or credential is stored in the repository. Secrets live in `.env`, which
  is excluded by `.gitignore`. Before each commit run `.\tools\check_secrets.ps1` (two OK lines expected).
- The audit tool uses a dedicated read-only account (`SEC_AUDITOR`), never `SYS`.
  `SYS`/`SYSTEM` is used only to build the lab, apply and roll back the hardening
  and run the extra tests.
- Fictional data only. The lab is a local container, not a production system.

## Use of AI

AI assistants (Claude) were used for guidance, script drafting and report writing. All scripts
were run and checked by the author on her own machine; all results come from real runs.

## Licenses and references

- Oracle AI Database 26ai Free: Oracle Free Use Terms and Conditions.
- Container image: gvenzl/oci-oracle-free, Apache-2.0 (https://github.com/gvenzl/oci-oracle-free).
- Oracle Database Security Guide and Oracle Database documentation (oracle.com/database/technologies, docs.oracle.com).
- CIS Benchmark for Oracle Database (complementary baseline).
