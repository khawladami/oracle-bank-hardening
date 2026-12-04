# Oracle Database Security Auditing and Hardening - Atlas Bank (Project 07)

Security assessment and hardening of an Oracle database for a fictional retail bank
(Atlas Bank). The project audits the database against a documented baseline, classifies
the findings by risk, applies corrective measures and re-runs the same audit to prove the
improvement.

> Status: work in progress (project deadline: 12 December 2026).

## Approach

```
Security baseline -> Audit scripts (SQL + Python) -> Findings -> Risk classification
      -> Hardening scripts -> Re-audit -> Before/after comparison and report
```

## Prerequisites

| Component | Version used |
|---|---|
| Windows 10/11 with Docker Desktop (WSL2) | at least 4 GB RAM allocated to Docker |
| Oracle AI Database 26ai Free (image `gvenzl/oracle-free`) | release 23.26.3.0.0, pinned by digest |
| SQLcl | Java 17 or later required |
| Python | 3.10 or later, `oracledb`, `python-dotenv` |
| Git | any recent version |

## Quick start

```powershell
Copy-Item .env.example .env      # then edit .env and set strong passwords
docker compose up -d
docker logs -f oracle-bank       # wait for "DATABASE IS READY TO USE!"
```

Further steps (audit account, vulnerable test schema, audit, hardening) are documented
as the project progresses.

## Repository structure

```
docs/        Requirements, client brief, indicators, journal, report plan, evidence
setup/       Environment and test-database creation scripts
audit/       SQL checks (audit/sql) and the Python audit runner
risk/        Risk assessment matrix and remediation plan
hardening/   Corrective scripts and rollback scripts
tests/       Unauthorized-access tests and repeatability tests
results/     Before/after audit results
```

## Security notes

- No password, key or credential is stored in this repository. Secrets live in `.env`,
  which is excluded by `.gitignore`; `.env.example` contains placeholders only.
- The database listener is bound to `127.0.0.1` only.
- The audit tool runs with a dedicated read-only account, never as `SYS`.
- All data is fictional test data.

## Licenses and references

- Oracle AI Database 26ai Free: Oracle Free Use Terms and Conditions.
- Container image and build scripts: Apache-2.0, Gerald Venzl (https://github.com/gvenzl/oci-oracle-free).
- Oracle Database Security Guide (Oracle documentation).
- CIS Benchmark for Oracle Database (complementary baseline).
