# Client brief - Atlas Bank (fictional)

> Atlas Bank is an invented company created for this academic project. Any resemblance to a
> real institution is coincidental. All data used in the project is fictional test data.

## 1. Company

| Item | Description |
|---|---|
| Name | Atlas Bank |
| Sector | Retail banking (current accounts, savings, card payments) |
| Size | Regional bank, about 60 branches and 400,000 customers (fictional figures) |
| Regulatory context | Banking supervision and data-protection obligations require demonstrable access control and traceability |

## 2. IT environment

- Core banking information system storing customers, accounts and transactions in an Oracle database.
- Several populations access the database: the core banking application, the DBA team, developers and support staff, and reporting tools.
- The reviewed database is a test copy of the production design, running Oracle AI Database 26ai Free in a container.

## 3. Project sponsor

The **Chief Information Security Officer (CISO)** of Atlas Bank commissions the assessment and
validates the remediation plan.

## 4. Business problem

An internal review found:

1. **Excessive database privileges**: accounts hold more rights than their role requires.
2. **Inconsistent security configurations**: profiles, parameters and audit settings differ and do not follow a common baseline.
3. **Insufficient control of administrative access**: privileged accounts are not tightly restricted and their actions are not systematically traced.

## 5. Assigned mission

Carry out a security assessment of the Oracle database, identify vulnerabilities and
misconfigurations, implement corrective measures and verify the improvement, with
repeatable evidence.

## 6. Operational constraints

| Constraint | Detail |
|---|---|
| Availability | Hardening must avoid prolonged service interruption; each change has a rollback script |
| Security | Least privilege, strong authentication policies, traceability of administrative actions |
| Budget | No paid options: Oracle Database Free only (Database Vault is not available) |
| Compatibility | Banking application accounts must keep working after hardening |
| Data | Test and anonymized data only |
| Deadline | Deliverables due 12 December 2026 |

## 7. Expected results

- A documented security baseline of at least 15 controls (target: 18) covering accounts, roles, privileges, authentication policies, auditing, network exposure and configuration.
- A risk assessment matrix and a remediation plan.
- A measurable compliance rate before and after hardening.
- Unauthorized access attempts that fail after hardening and are recorded in the audit trail.
- Tests that give the same results on every run.
