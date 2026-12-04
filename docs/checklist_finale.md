# Project 07 – Final Requirements and Validation Checklist

## Oracle Database Security Auditing and Hardening for a Banking Information System

**Student:** Khawla Dami  
**Program:** Master SIIA  
**Course:** Oracle Database Administration  
**Project type:** Individual project, subject to official authorization  
**Client:** Atlas Banque  
**Target submission date:** Saturday, December 12, 2026  
**Target completion date:** Friday, December 11, 2026  

---

# 1. Project organization

## 1.1 Individual project authorization

The general project guidelines specify a team of two engineering consultants. Because this project is being completed individually, official authorization from the supervising professor must be obtained and documented.

- [ ] Individual project officially authorized by the supervising professor
- [ ] Authorization evidence retained, such as an email or official announcement
- [ ] Individual responsibility clearly stated in the report
- [ ] All design, implementation, testing, documentation, and presentation tasks completed by the student
- [ ] Student able to explain the entire architecture, scripts, tests, and technical decisions

If authorization has not been obtained, the project must be completed by a team of two and the responsibility distribution must be documented.

---

# 2. Project defense format

The project defense lasts **15 minutes**.

| Activity | Duration | Status |
|---|---:|---|
| Context, business problem, solution, and architecture | 3 minutes | [ ] |
| Live technical demonstration | 5 minutes | [ ] |
| Tests, indicators, and measurable results | 2 minutes | [ ] |
| Committee questions and individual assessment | 5 minutes | [ ] |
| **Total** | **15 minutes** | [ ] |

## Defense preparation

- [ ] Presentation completed within the allocated time
- [ ] Demonstration completed within five minutes
- [ ] Technical commands prepared in execution order
- [ ] Questions from the committee simulated
- [ ] Offline copy of all deliverables available
- [ ] Presentation exported to both PPTX and PDF
- [ ] Demonstration screenshots available as a backup
- [ ] Local copy of the Git repository available
- [ ] Oracle environment tested before the defense

---

# 3. Mandatory deliverables

| ID | Deliverable | Required content | Status |
|---|---|---|---|
| D1 | Complete technical report | PDF, 25 to 40 pages excluding appendices, written in professional English, containing all 16 mandatory sections | [ ] |
| D2 | Separate defense presentation | PPTX or PDF, 12 to 15 slides, separate from the report | [ ] |
| D3 | Source code and executable scripts | SQL, PL/SQL if applicable, Python, Bash or PowerShell, hardening scripts, tests, configuration examples, and demonstration datasets | [ ] |
| D4 | GitHub or GitLab repository | README, prerequisites, installation, configuration, scripts, diagrams, tests, evidence, report, and presentation | [ ] |
| D5 | Working technical demonstration | Main functions, script execution, realistic banking scenario, incident simulation, results, and measurable indicators | [ ] |
| D6 | Security risk assessment matrix | Likelihood, impact, score, level, priority, and evidence | [ ] |
| D7 | Remediation plan | Corrective action, owner, priority, deadline, rollback, verification, status, and residual risk | [ ] |
| D8 | Hardening scripts | One controlled script per remediation, including a laboratory rollback procedure where appropriate | [ ] |
| D9 | Before-and-after compliance results | Same audit and same criteria executed before and after hardening | [ ] |
| D10 | Repeatability evidence | Three consecutive normalized executions producing identical control statuses | [ ] |

---

# 4. Client and professional scenario

## 4.1 Client company

- **Company:** Atlas Banque
- **Sector:** Banking and financial services
- **Project sponsor:** Database Security Manager or DBA Manager
- **Database platform:** Oracle Database Free
- **Laboratory database:** `FREEPDB1`
- **Consulting mission:** Oracle security assessment, remediation, validation, and compliance reporting

## 4.2 Business problem

Atlas Banque has identified:

- [ ] Excessive database privileges
- [ ] Inconsistent account configurations
- [ ] Unjustified `DBA` role assignments
- [ ] Unnecessary `ANY` system privileges
- [ ] Unused accounts that remain open
- [ ] Weak or inconsistent password policies
- [ ] Insufficient control over administrative actions
- [ ] Incomplete auditing of authentication events
- [ ] Excessive or undocumented network exposure
- [ ] Lack of repeatable compliance verification

## 4.3 Assigned mission

- [ ] Define a security baseline
- [ ] Audit Oracle accounts, roles, privileges, profiles, auditing, network exposure, and configuration
- [ ] Identify noncompliant configurations
- [ ] Classify risks using a documented method
- [ ] Prepare a remediation plan
- [ ] Implement hardening measures
- [ ] Test authorized and unauthorized operations
- [ ] Repeat the security audit
- [ ] Compare the before-and-after results
- [ ] Demonstrate measurable security improvement

---

# 5. Functional requirements

| ID | Requirement | Expected evidence | Status |
|---|---|---|---|
| FR-01 | A documented security baseline is defined before testing | `docs/security_baseline.md` | [ ] |
| FR-02 | At least 15 security controls are evaluated, with a target of 18 | Control catalog and results | [ ] |
| FR-03 | All required security categories are covered | Coverage matrix | [ ] |
| FR-04 | Every control has a clear compliance rule | Baseline documentation | [ ] |
| FR-05 | Every control produces technical evidence | SQL output, logs, JSON, or CSV | [ ] |
| FR-06 | The initial audit is executed before remediation | `results/before/` | [ ] |
| FR-07 | Noncompliant controls are identified | Initial compliance report | [ ] |
| FR-08 | Every noncompliance is risk-classified | Risk matrix | [ ] |
| FR-09 | Every significant risk has a remediation action | Remediation plan | [ ] |
| FR-10 | Critical laboratory misconfigurations are corrected | Hardening scripts and final audit | [ ] |
| FR-11 | Authorized access remains functional | Positive tests | [ ] |
| FR-12 | Unauthorized access attempts fail | Negative tests | [ ] |
| FR-13 | Sensitive operations are audited | Oracle unified audit evidence | [ ] |
| FR-14 | The same audit is repeated after hardening | `results/after/` | [ ] |
| FR-15 | Before-and-after results are compared automatically | Python comparison output | [ ] |
| FR-16 | Results are reproducible | Three normalized executions | [ ] |
| FR-17 | Scripts can be executed in a documented order | README and pipeline | [ ] |
| FR-18 | No real or confidential banking data is used | Test dataset review | [ ] |

---

# 6. Mandatory security-control catalog

The project evaluates **18 controls**, exceeding the minimum requirement of 15.

| Control ID | Security control | Main evidence source | Expected state | Status |
|---|---|---|---|---|
| SEC-01 | Unused accounts | `DBA_USERS` | Unused accounts are locked | [ ] |
| SEC-02 | Account status | `DBA_USERS` | No unjustified account remains open | [ ] |
| SEC-03 | Default Oracle accounts | `DBA_USERS` | Unused default accounts are locked | [ ] |
| SEC-04 | Unjustified `DBA` role | `DBA_ROLE_PRIVS` | `DBA` is restricted to authorized administration | [ ] |
| SEC-05 | Dangerous system privileges | `DBA_SYS_PRIVS` | No unjustified administrative privilege exists | [ ] |
| SEC-06 | Privileges containing `ANY` | `DBA_SYS_PRIVS` | Business and application accounts have no unjustified `ANY` privilege | [ ] |
| SEC-07 | Role grants with `ADMIN OPTION` | `DBA_ROLE_PRIVS` | No unjustified delegation is allowed | [ ] |
| SEC-08 | Object privileges with `GRANT OPTION` | `DBA_TAB_PRIVS` | No unjustified privilege delegation exists | [ ] |
| SEC-09 | Sensitive privileges granted to `PUBLIC` | `DBA_TAB_PRIVS` | No sensitive application object is exposed to `PUBLIC` | [ ] |
| SEC-10 | Failed login attempts | `DBA_PROFILES` | Maximum five failed attempts | [ ] |
| SEC-11 | Password lifetime | `DBA_PROFILES` | Maximum 90 days in the laboratory baseline | [ ] |
| SEC-12 | Password reuse policy | `DBA_PROFILES` | Password reuse is restricted | [ ] |
| SEC-13 | Unified auditing availability | `V$OPTION` | Unified auditing is available and verified | [ ] |
| SEC-14 | Failed logon auditing | Unified audit policies and trail | Failed authentication events are recorded | [ ] |
| SEC-15 | Administrative action auditing | Unified audit policies and trail | Sensitive administrative actions are recorded | [ ] |
| SEC-16 | Oracle listener exposure | `lsnrctl status`, `listener.ora` | Listener is exposed only on required interfaces | [ ] |
| SEC-17 | Published ports and Oracle services | `ss`, `netstat`, PowerShell, Docker inspection | Only required ports and services are exposed | [ ] |
| SEC-18 | Sensitive Oracle configuration parameters | `V$PARAMETER` and configuration files | Security-sensitive parameters are reviewed and justified | [ ] |

---

# 7. Security baseline requirements

For every control, the baseline must document:

- [ ] Control identifier
- [ ] Control name
- [ ] Security objective
- [ ] Expected configuration
- [ ] Oracle view, command, or configuration file used
- [ ] Compliance condition
- [ ] Noncompliance condition
- [ ] Risk severity
- [ ] Recommended remediation
- [ ] Verification procedure
- [ ] Rollback considerations
- [ ] Applicable limitations

Example:

```text
Control ID: SEC-04
Control name: Users with the DBA role
Expected state: No application or business account has the DBA role.
Evidence: DBA_ROLE_PRIVS
Severity: Critical
Failure condition: TEST_DBA, BANK_APP, or BANK_MANAGER has DBA.
Remediation: Revoke DBA and grant minimum required privileges.
Verification: The account no longer appears in DBA_ROLE_PRIVS for DBA.
```

---

# 8. Architecture requirements

## 8.1 Components to represent

- [ ] Consultant workstation
- [ ] Oracle Database Free
- [ ] Container database and `FREEPDB1`
- [ ] SQLcl
- [ ] SQL auditing scripts
- [ ] SQL hardening scripts
- [ ] SQL security tests
- [ ] Python comparison program
- [ ] Bash or PowerShell pipeline
- [ ] JSON and CSV results
- [ ] Audit logs and evidence
- [ ] GitHub or GitLab repository
- [ ] Fictitious banking schema
- [ ] Oracle listener and network boundary

## 8.2 Required architecture information

- [ ] Hardware and software components identified
- [ ] Role of every component explained
- [ ] Communication flows represented
- [ ] SQLcl-to-Oracle connection represented
- [ ] Oracle-to-JSON/CSV result flow represented
- [ ] Python processing flow represented
- [ ] Hardening workflow represented
- [ ] Testing workflow represented
- [ ] Evidence-storage mechanism represented
- [ ] Network exposure represented
- [ ] Security mechanisms represented
- [ ] Technical dependencies identified
- [ ] Maintainability decisions explained

## 8.3 Recommended diagrams

- [ ] Overall technical architecture diagram
- [ ] Audit and hardening activity diagram
- [ ] Before-and-after compliance workflow
- [ ] Simplified banking data model
- [ ] Demonstration sequence diagram
- [ ] Network exposure diagram, if Docker or remote access is used

Only diagrams that add technical value should be included.

---

# 9. Technology assessment and justification

The report must compare reasonable alternatives and justify the selected tools.

| Need | Alternatives | Selected option | Justification completed |
|---|---|---|---|
| Oracle command-line client | SQLcl, SQL*Plus | SQLcl | [ ] |
| Security assessment logic | SQL only, SQL plus Python | SQL plus Python | [ ] |
| Automation | Bash, PowerShell | Based on operating system | [ ] |
| Version control | GitHub, GitLab | To be specified | [ ] |
| Laboratory database | Oracle Database Free, another Oracle edition | Oracle Database Free | [ ] |
| Result format | TXT, CSV, JSON | TXT, CSV, and JSON | [ ] |
| Visualization | Manual chart, Python Matplotlib | Python Matplotlib | [ ] |

Additional validation:

- [ ] Exact Oracle version documented
- [ ] Exact SQLcl version documented
- [ ] Exact Python version documented
- [ ] Exact operating-system version documented
- [ ] Docker version documented if used
- [ ] Selected features verified as available in Oracle Database Free
- [ ] Official Oracle documentation referenced
- [ ] Every tool choice justified according to project constraints

---

# 10. Identity, privilege, and administrative-account requirements

## 10.1 Account separation

| Account | Function | Required limitation | Status |
|---|---|---|---|
| `SYS` | Initial setup and indispensable administrative operations | Used only when required and fully documented | [ ] |
| `SEC_ADMIN` | Controlled hardening operations | Receives only required administrative privileges | [ ] |
| `SEC_AUDITOR` | Read-only security assessment | No `DBA` role | [ ] |
| `BANK_OWNER` | Owner of banking objects | Not used by the business application | [ ] |
| `BANK_APP` | Application operations | Only required object privileges | [ ] |
| `BANK_MANAGER` | Business consultation | Read access only to authorized objects | [ ] |
| `TEST_DBA` | Simulated excessive privilege | Used only in the laboratory | [ ] |
| `OLD_EMPLOYEE` | Simulated unused account | Locked during hardening | [ ] |

## 10.2 Correct use of `SYSDBA`

- [ ] Audit execution uses a dedicated limited account whenever technically possible
- [ ] `SYSDBA` is used only for operations that require administrative authority
- [ ] Every `SYSDBA` operation is documented
- [ ] `SYSDBA` credentials are never stored in scripts
- [ ] The audit account never receives the `DBA` role
- [ ] Administrative and audit duties remain separated

---

# 11. Credential and sensitive-information requirements

- [ ] No password is hardcoded in SQL, Python, Bash, or PowerShell
- [ ] No password is committed to Git
- [ ] No actual `.env` file is committed
- [ ] `.env` is listed in `.gitignore`
- [ ] `.env.example` contains fictitious placeholders only
- [ ] Password input is masked where possible
- [ ] No private key is committed
- [ ] No Oracle wallet is committed
- [ ] No confidential hostname or address is published
- [ ] Git history is checked for accidentally committed secrets
- [ ] Screenshots do not expose passwords
- [ ] Report and presentation do not expose credentials

Recommended paths:

```text
config/.env.example
config/.env
.gitignore
```

---

# 12. Test-data requirements

- [ ] Only fictitious or anonymized data is used
- [ ] No real customer name is used
- [ ] No real account number is used
- [ ] No real banking transaction is used
- [ ] Dataset purpose is documented
- [ ] Dataset can be recreated using scripts
- [ ] Sample data is included in the repository
- [ ] Data contains enough records to demonstrate access control
- [ ] Data does not contain unnecessary personal information

---

# 13. Network-exposure requirements

| ID | Network requirement | Evidence | Status |
|---|---|---|---|
| NET-01 | Listener addresses are reviewed | `lsnrctl status` and `listener.ora` | [ ] |
| NET-02 | Published Oracle ports are identified | `ss`, `netstat`, PowerShell, or Docker | [ ] |
| NET-03 | Registered Oracle services are reviewed | `lsnrctl services` | [ ] |
| NET-04 | Listener is restricted to required interfaces | Configuration evidence | [ ] |
| NET-05 | Port 1521 exposure is justified | Network diagram and configuration | [ ] |
| NET-06 | Docker port publication is reviewed | `docker ps` and `docker inspect` | [ ] |
| NET-07 | Firewall rules are documented | Firewall output or screenshot | [ ] |
| NET-08 | Unnecessary services are disabled or documented | Before-and-after evidence | [ ] |
| NET-09 | Connection encryption limitations are documented | Oracle Net configuration review | [ ] |
| NET-10 | Authorized connectivity is tested | Successful SQLcl connection | [ ] |
| NET-11 | Unintended remote exposure is tested | Controlled network test | [ ] |

When remote access is not required, binding Oracle to a local interface should be considered. Any network change must be tested carefully to avoid breaking the demonstration.

---

# 14. Risk-assessment requirements

## 14.1 Risk-scoring method

```text
Risk score = Likelihood × Impact
```

Both likelihood and impact use values from 1 to 5.

| Score | Risk level | Required treatment |
|---:|---|---|
| 1–4 | Low | Monitor or accept with justification |
| 5–9 | Medium | Planned remediation |
| 10–16 | High | Priority remediation |
| 17–25 | Critical | Immediate remediation |

## 14.2 Risk-matrix fields

- [ ] Risk ID
- [ ] Related control ID
- [ ] Finding
- [ ] Affected account or component
- [ ] Likelihood
- [ ] Impact
- [ ] Risk score
- [ ] Risk level
- [ ] Technical evidence
- [ ] Business impact
- [ ] Recommended treatment
- [ ] Status

Required file:

```text
docs/risk_assessment_matrix.csv
```

---

# 15. Remediation-plan requirements

The remediation plan must be separate from the risk matrix.

| Required field | Example |
|---|---|
| Risk ID | `R-04` |
| Control ID | `SEC-06` |
| Finding | `BANK_APP has CREATE ANY TABLE` |
| Corrective action | `REVOKE CREATE ANY TABLE FROM BANK_APP` |
| Priority | Immediate |
| Responsible person | Khawla Dami |
| Target date | Project planning date |
| Hardening script | `sql/hardening/SEC-06_revoke_any.sql` |
| Rollback script | `sql/rollback/SEC-06_restore_lab.sql` |
| Verification test | `sql/tests/SEC-06_verify.sql` |
| Expected evidence | No matching row in `DBA_SYS_PRIVS` |
| Status | Open, In progress, or Closed |
| Residual risk | Low, Medium, High, or Critical |

Validation:

- [ ] Every critical risk has a remediation
- [ ] Every high risk has a remediation or documented acceptance
- [ ] Every corrective action has an owner
- [ ] Every corrective action has a priority
- [ ] Every corrective action has a target date
- [ ] Every corrective action has a verification test
- [ ] Every corrective action has a rollback consideration
- [ ] Residual risk is assessed after remediation

Required file:

```text
docs/remediation_plan.csv
```

---

# 16. Hardening-script requirements

Recommended structure:

```text
sql/
├── hardening/
│   ├── SEC-01_lock_unused_account.sql
│   ├── SEC-04_revoke_dba.sql
│   ├── SEC-06_revoke_any_privileges.sql
│   ├── SEC-10_create_secure_profile.sql
│   └── SEC-15_enable_admin_audit.sql
└── rollback/
    ├── SEC-01_unlock_lab_account.sql
    ├── SEC-04_restore_lab_dba.sql
    ├── SEC-06_restore_lab_privileges.sql
    ├── SEC-10_restore_previous_profile.sql
    └── SEC-15_disable_lab_audit.sql
```

Each hardening script must:

- [ ] Identify the related control
- [ ] Display the current container
- [ ] Verify that it is running in `FREEPDB1`
- [ ] Stop or warn if executed in the wrong container
- [ ] Display the configuration before correction
- [ ] Apply one controlled correction
- [ ] Display the configuration after correction
- [ ] Produce a clear success or failure message
- [ ] Be documented in the README
- [ ] Be tested independently
- [ ] Avoid hardcoded credentials

Each rollback script must:

- [ ] Be clearly marked as laboratory-only
- [ ] Display a security warning
- [ ] Restore only the documented previous state
- [ ] Require deliberate execution
- [ ] Never run automatically against a production system
- [ ] Be tested before the demonstration

---

# 17. Testing requirements

Every test case must include:

- [ ] Test ID
- [ ] Related requirement or control
- [ ] Objective
- [ ] Preconditions
- [ ] Test account
- [ ] Command or script
- [ ] Expected result
- [ ] Actual result
- [ ] Pass or Fail status
- [ ] Log or screenshot reference
- [ ] Test date
- [ ] Corrective action if the test fails

## Required positive tests

| Test ID | Scenario | Expected result | Status |
|---|---|---|---|
| T-P01 | `BANK_APP` connects with valid credentials | Connection succeeds | [ ] |
| T-P02 | `BANK_APP` accesses an authorized banking object | Operation succeeds | [ ] |
| T-P03 | `BANK_MANAGER` reads an authorized object | Query succeeds | [ ] |
| T-P04 | `SEC_AUDITOR` runs authorized audit queries | Audit succeeds | [ ] |

## Required negative tests

| Test ID | Scenario | Expected result | Status |
|---|---|---|---|
| T-N01 | `OLD_EMPLOYEE` attempts to connect | Connection fails | [ ] |
| T-N02 | `TEST_DBA` attempts to create a user after remediation | Operation fails | [ ] |
| T-N03 | `BANK_APP` attempts to create an object in another schema | Operation fails | [ ] |
| T-N04 | `BANK_MANAGER` reads an unauthorized table | Query fails | [ ] |
| T-N05 | Repeated invalid passwords are entered | Account is locked according to policy | [ ] |
| T-N06 | Unauthorized privilege delegation is attempted | Operation fails | [ ] |

## Audit validation tests

- [ ] Failed login recorded
- [ ] Administrative action recorded
- [ ] `GRANT` or `REVOKE` action recorded
- [ ] Database user responsible for the event identified
- [ ] Timestamp recorded
- [ ] Return code interpreted
- [ ] Audit policy responsible for the event documented

---

# 18. Before-and-after compliance requirements

## 18.1 Initial audit

Required outputs:

```text
results/before/controls.json
results/before/controls.csv
results/before/full_audit.log
results/before/evidence/
```

Validation:

- [ ] All 18 controls are present
- [ ] Every control has a status
- [ ] Every status is supported by evidence
- [ ] Initial compliance rate is calculated
- [ ] Critical risks are counted
- [ ] High risks are counted
- [ ] No hardening was applied before evidence collection

## 18.2 Final audit

Required outputs:

```text
results/after/controls.json
results/after/controls.csv
results/after/full_audit.log
results/after/evidence/
```

Validation:

- [ ] Same control IDs used
- [ ] Same audit queries used
- [ ] Same compliance rules used
- [ ] Same risk thresholds used
- [ ] Final compliance rate calculated
- [ ] Remaining risks documented
- [ ] Residual risk evaluated

## 18.3 Comparison outputs

```text
results/comparison/before_after.csv
results/comparison/summary.json
results/comparison/summary.txt
results/comparison/compliance_chart.png
results/comparison/risk_chart.png
```

- [ ] Corrected controls identified
- [ ] Unchanged controls identified
- [ ] Remaining noncompliance identified
- [ ] Improvement in compliance points calculated
- [ ] Critical-risk reduction calculated
- [ ] High-risk reduction calculated
- [ ] Results interpreted in business terms

---

# 19. Repeatability requirements

Three consecutive audits must be performed against the same database state.

Required files:

```text
results/repeatability/run_01.json
results/repeatability/run_02.json
results/repeatability/run_03.json
results/repeatability/comparison.txt
```

The normalized comparison must ignore:

- timestamps;
- session identifiers;
- execution duration;
- audit-event identifiers;
- non-deterministic row order when no `ORDER BY` is used.

The following elements must remain identical:

- [ ] Number of controls
- [ ] Control identifiers
- [ ] Compliance statuses
- [ ] Finding counts
- [ ] Risk levels
- [ ] Compliance rate
- [ ] Number of critical risks
- [ ] Number of high risks

Target:

```text
100% identical normalized control statuses across three executions.
```

- [ ] Run 1 completed
- [ ] Run 2 completed
- [ ] Run 3 completed
- [ ] Normalized comparison completed
- [ ] Differences investigated
- [ ] Repeatability result included in the report

---

# 20. Measurable-indicator requirements

Indicators must be defined before the tests in:

```text
docs/indicators.md
```

| Indicator | Formula or method | Target | Status |
|---|---|---|---|
| Control coverage | Executed controls ÷ planned controls × 100 | 100% | [ ] |
| Initial compliance rate | Compliant controls ÷ total controls × 100 | Measured | [ ] |
| Final compliance rate | Compliant controls ÷ total controls × 100 | Higher than initial | [ ] |
| Compliance improvement | Final rate − initial rate | Positive | [ ] |
| Critical-risk reduction | Before versus after | All simulated critical risks remediated | [ ] |
| High-risk reduction | Before versus after | Measurable reduction | [ ] |
| Test success rate | Passed tests ÷ executed tests × 100 | 100% for acceptance tests | [ ] |
| Unauthorized-access blocking rate | Blocked unauthorized attempts ÷ attempts × 100 | 100% | [ ] |
| Audit repeatability | Identical normalized statuses ÷ three runs | 100% | [ ] |
| Audit execution time | Measured with script timing | Recorded | [ ] |
| Hardening execution time | Measured with script timing | Recorded | [ ] |
| Manual-operation reduction | Manual steps before versus after automation | Measured | [ ] |
| Number of excessive privileges removed | Count of revoked privileges | Recorded | [ ] |
| Number of unused accounts locked | Count from audit results | Recorded | [ ] |

No synthetic or invented results may be used.

---

# 21. Automation and code-quality requirements

- [ ] SQL scripts organized by function
- [ ] Python code organized into functions
- [ ] Bash or PowerShell pipeline documented
- [ ] Clear file and variable names used
- [ ] Comments explain security decisions
- [ ] Scripts return meaningful exit codes
- [ ] Errors are handled and logged
- [ ] Every script has execution instructions
- [ ] Repetitive operations are automated
- [ ] Scripts are reusable
- [ ] Results are deterministic where possible
- [ ] SQL queries include `ORDER BY` where stable output is required
- [ ] Credentials are loaded securely
- [ ] No secret is printed to logs
- [ ] Scripts are tested using the documented environment
- [ ] Main scripts can be explained during the defense

Recommended pipeline:

```text
1. Validate environment
2. Validate database connection
3. Create or reset laboratory
4. Run initial audit
5. Export initial results
6. Generate risk assessment
7. Apply hardening
8. Run positive and negative tests
9. Run final audit
10. Export final results
11. Compare results
12. Generate charts and summary
13. Run repeatability verification
```

---

# 22. Repository requirements

Recommended structure:

```text
oracle-security-hardening/
├── README.md
├── LICENSE
├── .gitignore
├── config/
│   └── .env.example
├── docs/
│   ├── architecture/
│   ├── security_baseline.md
│   ├── indicators.md
│   ├── risk_assessment_matrix.csv
│   ├── remediation_plan.csv
│   ├── test_plan.md
│   ├── journal.md
│   └── evidence/
├── sql/
│   ├── setup/
│   ├── audit/
│   ├── hardening/
│   ├── rollback/
│   └── tests/
├── python/
│   ├── compare_audits.py
│   ├── classify_risks.py
│   └── generate_charts.py
├── scripts/
│   ├── run_audit.sh
│   ├── run_hardening.sh
│   ├── run_tests.sh
│   └── full_pipeline.sh
├── results/
│   ├── before/
│   ├── after/
│   ├── comparison/
│   └── repeatability/
├── report/
│   └── final_report.pdf
└── presentation/
    ├── project_defense.pptx
    └── project_defense.pdf
```

Repository validation:

- [ ] README explains the business problem
- [ ] README explains the architecture
- [ ] Hardware prerequisites documented
- [ ] Software prerequisites documented
- [ ] Exact versions documented
- [ ] Installation procedure documented
- [ ] Configuration procedure documented
- [ ] Script execution order documented
- [ ] Reset procedure documented
- [ ] Testing procedure documented
- [ ] Expected results documented
- [ ] Diagram sources included
- [ ] Final report included
- [ ] Final presentation included
- [ ] No password included
- [ ] No private key included
- [ ] No `.env` included
- [ ] No confidential data included
- [ ] Git history reviewed for secrets
- [ ] Repository tested using only the README

---

# 23. Technical-report requirements

The final report must contain **25 to 40 pages excluding appendices** and must be written in clear, professional English.

## Mandatory sections

1. Cover Page  
2. Abstract and Keywords  
3. General Introduction  
4. Client Company Presentation  
5. Requirements Analysis and Project Specifications  
6. Technology Assessment and Justification  
7. System Design and Architecture  
8. Implementation Environment  
9. Solution Implementation  
10. Practical Usage Examples  
11. Testing and Validation  
12. Performance and Reliability Evaluation  
13. Challenges Encountered and Solutions  
14. Discussion and Future Improvements  
15. General Conclusion  
16. References and Appendices  

## Report validation

- [ ] Institution included
- [ ] Master’s program included
- [ ] Course name included
- [ ] Project title included
- [ ] Student name included
- [ ] Supervising professor included
- [ ] Academic year included
- [ ] Abstract summarizes problem, mission, solution, and results
- [ ] Keywords included
- [ ] Client and sponsor presented
- [ ] Requirements and constraints documented
- [ ] Acceptance criteria documented
- [ ] Alternative technologies compared
- [ ] Technical choices justified
- [ ] Architecture diagram included
- [ ] Data and communication flows explained
- [ ] Security mechanisms explained
- [ ] Software versions documented
- [ ] Installation prerequisites documented
- [ ] Main implementation stages explained
- [ ] Important code excerpts included
- [ ] Long scripts kept in Git
- [ ] Practical scenarios included
- [ ] Positive and negative tests documented
- [ ] Before-and-after comparison included
- [ ] Real indicators included
- [ ] Tables and graphs interpreted
- [ ] Audit reliability discussed
- [ ] Repeatability result included
- [ ] Technical challenges explained
- [ ] Troubleshooting steps explained
- [ ] Limitations discussed
- [ ] Residual risks discussed
- [ ] Future improvements proposed
- [ ] Official references included
- [ ] AI assistance acknowledged appropriately
- [ ] Every screenshot has a number, title, explanation, and interpretation
- [ ] No screenshot is included without analysis
- [ ] Report exported to PDF
- [ ] Final PDF reviewed page by page

---

# 24. Presentation requirements

The defense presentation must contain **12 to 15 slides** and remain separate from the technical report.

Recommended slide plan:

| Slide | Content | Status |
|---:|---|---|
| 1 | Project title and student | [ ] |
| 2 | Atlas Banque and professional context | [ ] |
| 3 | Business problem | [ ] |
| 4 | Mission, requirements, and acceptance criteria | [ ] |
| 5 | Technical architecture | [ ] |
| 6 | Technologies and justification | [ ] |
| 7 | Security baseline and 18 controls | [ ] |
| 8 | Initial audit results | [ ] |
| 9 | Risk matrix and remediation priorities | [ ] |
| 10 | Hardening measures | [ ] |
| 11 | Security tests and incident simulation | [ ] |
| 12 | Before-and-after results | [ ] |
| 13 | Network and administrative-access security | [ ] |
| 14 | Limitations and recommendations | [ ] |
| 15 | Conclusion | [ ] |

Presentation quality:

- [ ] No long paragraphs
- [ ] Architecture diagram readable
- [ ] Real screenshots used selectively
- [ ] Before-and-after graph included
- [ ] Main findings clearly visible
- [ ] Demonstration transition prepared
- [ ] Presentation exported to PDF
- [ ] Backup copy stored locally

---

# 25. Five-minute demonstration checklist

| Time | Demonstration activity | Status |
|---|---|---|
| 0:00–0:45 | Display a critical initial noncompliance | [ ] |
| 0:45–1:30 | Run the relevant audit control | [ ] |
| 1:30–2:15 | Display risk classification and remediation | [ ] |
| 2:15–3:00 | Execute the hardening script | [ ] |
| 3:00–3:45 | Execute an unauthorized operation | [ ] |
| 3:45–4:20 | Display the Oracle error and audit record | [ ] |
| 4:20–5:00 | Repeat the control and display improvement | [ ] |

Recommended scenario:

1. Show `TEST_DBA` with excessive administrative access.
2. Run the related control.
3. Display the critical risk.
4. Revoke the excessive privilege.
5. Attempt to create a user with `TEST_DBA`.
6. Show that the command fails.
7. Display the corresponding audit evidence.
8. Repeat the control.
9. Show the final compliant status.
10. Display the before-and-after compliance chart.

Demonstration preparation:

- [ ] Database reset script prepared
- [ ] Demonstration account states verified
- [ ] Commands stored in execution order
- [ ] Audit output prepared
- [ ] Screenshots available as backup
- [ ] Graph available offline
- [ ] No password displayed
- [ ] Demonstration performed twice without error

---

# 26. Licensing and compliance requirements

- [ ] Exact Oracle Database Free version identified
- [ ] Official Oracle download or image source documented
- [ ] Applicable Oracle terms of use referenced
- [ ] Docker image name and exact tag documented if used
- [ ] Docker-image license information verified from its repository
- [ ] SQLcl source and version documented
- [ ] Python package versions documented
- [ ] Open-source licenses reviewed where applicable
- [ ] Only features available in the selected Oracle edition are used
- [ ] No unsupported commercial option is presented as an Oracle Free feature
- [ ] Only authorized test data is processed

Do not state a license without retaining the corresponding official reference in the technical report.

---

# 27. Artificial-intelligence usage requirements

- [ ] AI-generated or adapted scripts reviewed line by line
- [ ] Every script tested locally
- [ ] Student understands every major command
- [ ] Student can modify and correct the scripts
- [ ] AI assistance acknowledged in the report
- [ ] Official Oracle documentation used to verify commands
- [ ] No unverified generated result included
- [ ] No invented measurement included
- [ ] Personal technical contribution clearly explained
- [ ] AI does not replace the student’s engineering analysis

---

# 28. Work journal and decision record

Required file:

```text
docs/journal.md
```

The journal must record:

- [ ] Date
- [ ] Work completed
- [ ] Technical decision
- [ ] Reason for the decision
- [ ] Problem encountered
- [ ] Diagnosis
- [ ] Corrective action
- [ ] Result
- [ ] Evidence path
- [ ] Remaining work
- [ ] Related Git commit

A separate architecture-decision record may be used for important choices:

```text
docs/decisions/
├── ADR-001-oracle-free.md
├── ADR-002-sqlcl.md
├── ADR-003-python-results.md
└── ADR-004-network-exposure.md
```

---

# 29. Final acceptance criteria

| ID | Acceptance criterion | Required evidence | Status |
|---|---|---|---|
| A1 | At least 15 controls are defined, with a target of 18 | `docs/security_baseline.md` | [ ] |
| A2 | Accounts, roles, privileges, authentication, auditing, network, and configuration are covered | Control-coverage matrix | [ ] |
| A3 | All controls are executed before correction | `results/before/controls.json` | [ ] |
| A4 | Every noncompliance is risk-classified | Risk matrix | [ ] |
| A5 | A separate remediation plan is documented | `docs/remediation_plan.csv` | [ ] |
| A6 | Critical laboratory misconfigurations are corrected | Hardening scripts and final results | [ ] |
| A7 | Excessive roles and privileges are revoked | `DBA_ROLE_PRIVS` and `DBA_SYS_PRIVS` | [ ] |
| A8 | Unused accounts are locked | `DBA_USERS` | [ ] |
| A9 | Authorized operations remain functional | Positive tests | [ ] |
| A10 | Unauthorized access attempts fail | Negative tests | [ ] |
| A11 | Sensitive events are recorded | `UNIFIED_AUDIT_TRAIL` | [ ] |
| A12 | Oracle network exposure is reviewed and limited | Listener, port, and firewall evidence | [ ] |
| A13 | The same audit is executed after hardening | `results/after/controls.json` | [ ] |
| A14 | Improvements are measured and interpreted | Comparison table and graphs | [ ] |
| A15 | Three normalized executions produce identical statuses | `results/repeatability/` | [ ] |
| A16 | No secret exists in scripts or Git history | Secret review and `.gitignore` | [ ] |
| A17 | The solution is reproducible from the README | Reproduction test | [ ] |
| A18 | Residual risks and limitations are documented | Report discussion section | [ ] |
| A19 | All five mandatory deliverables are submitted | Submission checklist | [ ] |
| A20 | Individual-project authorization is documented where required | Authorization evidence | [ ] |
| A21 | Student can explain every major component | Defense rehearsal | [ ] |

---

# 30. Global success criteria

- [ ] Business problem understood and clearly explained
- [ ] Client requirements documented
- [ ] Functional and technical requirements identified
- [ ] Operational constraints documented
- [ ] Architecture is coherent and justified
- [ ] Technology choices are compared and justified
- [ ] Working security-assessment solution developed
- [ ] Main functions demonstrated
- [ ] Tests are reproducible and documented
- [ ] Results are concrete and measurable
- [ ] Critical test misconfigurations are remediated
- [ ] Unauthorized operations fail
- [ ] Important operations are audited
- [ ] Network exposure is reviewed
- [ ] Incidents and technical difficulties are analyzed
- [ ] Limitations and residual risks are documented
- [ ] All deliverables are submitted
- [ ] Repository is organized and reproducible
- [ ] Installation and operation are documented
- [ ] Report is complete and professional
- [ ] Presentation respects the required format
- [ ] Student can defend every technical decision independently

---

# 31. Final submission checklist

## Technical environment

- [ ] Oracle Database Free starts correctly
- [ ] `FREEPDB1` is open
- [ ] Listener functions correctly
- [ ] SQLcl connects correctly
- [ ] Python environment functions correctly
- [ ] Audit account has appropriate privileges
- [ ] Demonstration accounts are in the expected state

## Security assessment

- [ ] All 18 controls execute correctly
- [ ] Initial results preserved
- [ ] Final results preserved
- [ ] Risk matrix complete
- [ ] Remediation plan complete
- [ ] Residual risks documented
- [ ] Network evidence collected

## Tests

- [ ] Positive tests completed
- [ ] Negative tests completed
- [ ] Incident simulation completed
- [ ] Audit records verified
- [ ] Three repeatability runs completed
- [ ] Test results marked Pass or Fail

## Deliverables

- [ ] Final report in PDF
- [ ] Final presentation in PPTX
- [ ] Final presentation in PDF
- [ ] SQL scripts
- [ ] Python programs
- [ ] Bash or PowerShell scripts
- [ ] Configuration example
- [ ] Test dataset
- [ ] Architecture diagrams
- [ ] Before-and-after results
- [ ] Risk matrix
- [ ] Remediation plan
- [ ] Git repository
- [ ] Complete README
- [ ] Demonstration backup folder

## Security review

- [ ] No password in source files
- [ ] No password in documentation
- [ ] No password visible in screenshots
- [ ] No `.env` committed
- [ ] No private key committed
- [ ] No real banking data used
- [ ] Git history reviewed
- [ ] `SYSDBA` usage documented and minimized

## Defense readiness

- [ ] Three-minute context section rehearsed
- [ ] Five-minute demonstration rehearsed
- [ ] Two-minute results section rehearsed
- [ ] Answers to technical questions prepared
- [ ] Presentation tested on the defense computer
- [ ] Offline files available
- [ ] Student can complete the presentation without reading
- [ ] Student can explain and modify the main scripts

---

# Final validation

The project is considered ready only when the following complete chain is demonstrated:

```text
Business problem
        ↓
Requirements and acceptance criteria
        ↓
Technology assessment
        ↓
Technical and security architecture
        ↓
Security baseline with 18 controls
        ↓
Initial Oracle security audit
        ↓
Noncompliance identification
        ↓
Risk classification
        ↓
Remediation plan
        ↓
Oracle hardening
        ↓
Positive and negative security tests
        ↓
Network and audit verification
        ↓
Final audit using identical criteria
        ↓
Before-and-after comparison
        ↓
Three-run repeatability verification
        ↓
Report, Git repository, presentation, and demonstration
```