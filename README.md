# Online Library Management System — Oracle SQL & PL/SQL

A complete, normalized (**3NF**) **Oracle SQL & PL/SQL** implementation of an **Online Library Management System**, structured progressively across **15 weekly modules**—from Software Requirement Specification (SRS) and Entity-Relationship modeling through DDL, DML, analytical queries, RBAC security, PL/SQL programming, compound triggers, packages, views, and integration testing.

> **Target Platform:** Oracle Database 21c Express Edition (`XEPDB1`) • Oracle SQL\*Plus / SQLcl / SQL Developer (compatible with Oracle 11g–21c)

---

## Entity-Relationship Diagram (ERD)

![Online Library Management System ER Diagram](diagrams/er_diagram.png)

<details>
<summary><strong>View 3NF Relational Schema Diagram (Crow's Foot Notation &amp; Oracle Data Types)</strong></summary>

![Online Library Management System 3NF Relational Schema](diagrams/relational_schema.png)

</details>

- **Vector & Source Formats:** [`diagrams/er_diagram.svg`](diagrams/er_diagram.svg) • [`diagrams/relational_schema.svg`](diagrams/relational_schema.svg) • [`diagrams/erd.mmd`](diagrams/erd.mmd)

---

## Architecture Highlights

- **15 Relational Tables (14 Core + 1 Audit):**
  - *Catalog & Physical Inventory:* `CATEGORY`, `PUBLISHER`, `AUTHOR`, `BOOK`, `BOOK_AUTHOR` (M:N), `BOOK_COPY` (accession-level tracking)
  - *Members & RBAC Security:* `MEMBER`, `APP_ROLE`, `USER_ACCOUNT` (`0..1` portal link), `MEMBER_AUDIT`
  - *Circulation & Configurable Policy:* `LIBRARY_POLICY`, `BOOK_ISSUE`, `BOOK_RETURN`
  - *Fines & Payment Ledger:* `FINE`, `FINE_PAYMENT` (supports partial payments, waivers & full reconciliation)
- **Database Automation Layer (`Week 14`):**
  - **14 Sequences** + **13 `BEFORE INSERT` key-generation triggers**
  - **Compound Trigger (`TRG_PAYMENT_VALIDATE`)** preventing overpayments without `ORA-04091` mutating-table errors
  - **Audit & Price Triggers:** `TRG_MEMBER_AUDIT` and `TRG_BOOK_PRICE_CHECK`
  - **PL/SQL Packages:** `PKG_CIRCULATION` (`ISSUE_BOOK`, `RENEW_BOOK`, `RETURN_BOOK`, `PAY_FINE`) & `PKG_REPORTS`
  - **3 External Reporting Views:** `VW_AVAILABLE_BOOKS`, `VW_CURRENT_ISSUES`, `VW_FINE_BALANCE`
  - **10 Indexes:** 9 search/FK B-tree indexes + `UQ_ACTIVE_COPY_ISSUE` (function-based unique index preventing concurrent double-loans on any copy)

---

## Repository Structure

```text
LibraryManagement/
├── README.md                                          # Project overview, diagrams & 15-week execution guide
├── diagrams/                                          # Clean vector (SVG), high-res PNG & Mermaid diagrams
│   ├── er_diagram.png
│   ├── er_diagram.svg
│   ├── relational_schema.png
│   ├── relational_schema.svg
│   └── erd.mmd
├── sql/                                               # Complete runnable Oracle SQL & PL/SQL scripts (Weeks 01–15)
│   ├── run_all.sql                                    # Master SQL*Plus / SQLcl runner
│   ├── week_01_requirement_analysis.sql
│   ├── ...
│   └── week_15_integration_testing_and_reports.sql
├── docs/                                              # Weekly study guides + complete formal project report
│   ├── COMPLETE_PROJECT_DOCUMENTATION.md              # Full project report (SRS, 3-Schema, Data Dictionary, 3NF, Tests)
│   ├── week_01_requirement_analysis.md
│   ├── ...
│   └── week_15_integration_testing_and_deployment.md
└── output/                                            # Executed SQL Developer / Oracle output PDFs (Weeks 01–15)
    ├── week_01_output.pdf
    ├── ...
    └── week_15_output.pdf
```

---

## Complete 15-Week Curriculum, SQL, Documentation & Outputs

| Week | Module Title | Oracle SQL Script | Documentation | Output PDF |
| :---: | :--- | :--- | :--- | :--- |
| **01** | Requirement Analysis & SRS | [`week_01_requirement_analysis.sql`](sql/week_01_requirement_analysis.sql) | [Week 01 Guide](docs/week_01_requirement_analysis.md) | [Week 01 Output](output/week_01_output.pdf) |
| **02** | Entities, Attributes & Three-Schema Architecture | [`week_02_entities_and_attributes.sql`](sql/week_02_entities_and_attributes.sql) | [Week 02 Guide](docs/week_02_entities_and_database_architecture.md) | [Week 02 Output](output/week_02_output.pdf) |
| **03** | ER Model, Cardinality & 3NF Normalization | [`week_03_er_model_and_normalization.sql`](sql/week_03_er_model_and_normalization.sql) | [Week 03 Guide](docs/week_03_er_model_and_normalization.md) | [Week 03 Output](output/week_03_output.pdf) |
| **04** | Oracle `XEPDB1` Setup, Tablespaces & Users | [`week_04_oracle_setup_and_security.sql`](sql/week_04_oracle_setup_and_security.sql) | [Week 04 Guide](docs/week_04_oracle_environment_and_setup.md) | [Week 04 Output](output/week_04_output.pdf) |
| **05** | Core Tables & Integrity Constraints (DDL) | [`week_05_ddl_tables_and_constraints.sql`](sql/week_05_ddl_tables_and_constraints.sql) | [Week 05 Guide](docs/week_05_ddl_tables_and_constraints.md) | [Week 05 Output](output/week_05_output.pdf) |
| **06** | Sample Data Population & DML Transactions | [`week_06_dml_sample_data.sql`](sql/week_06_dml_sample_data.sql) | [Week 06 Guide](docs/week_06_dml_and_sample_data.md) | [Week 06 Output](output/week_06_output.pdf) |
| **07** | Basic SQL Queries, Operators & Functions | [`week_07_basic_queries_and_functions.sql`](sql/week_07_basic_queries_and_functions.sql) | [Week 07 Guide](docs/week_07_basic_queries_and_functions.md) | [Week 07 Output](output/week_07_output.pdf) |
| **08** | Aggregate Functions, `GROUP BY` & Reports | [`week_08_aggregate_queries_and_reports.sql`](sql/week_08_aggregate_queries_and_reports.sql) | [Week 08 Guide](docs/week_08_aggregate_queries_and_reports.md) | [Week 08 Output](output/week_08_output.pdf) |
| **09** | Joins, Set Operators & Role Security (DCL) | [`week_09_joins_set_operations_and_dcl.sql`](sql/week_09_joins_set_operations_and_dcl.sql) | [Week 09 Guide](docs/week_09_joins_set_operations_and_dcl.md) | [Week 09 Output](output/week_09_output.pdf) |
| **10** | PL/SQL Fundamentals & Control Structures | [`week_10_plsql_fundamentals.sql`](sql/week_10_plsql_fundamentals.sql) | [Week 10 Guide](docs/week_10_plsql_fundamentals.md) | [Week 10 Output](output/week_10_output.pdf) |
| **11** | PL/SQL Cursors & Exception Handling | [`week_11_cursors_and_exceptions.sql`](sql/week_11_cursors_and_exceptions.sql) | [Week 11 Guide](docs/week_11_cursors_and_exceptions.md) | [Week 11 Output](output/week_11_output.pdf) |
| **12** | ACID Transactions & Circulation Workflows | [`week_12_transactions_and_workflows.sql`](sql/week_12_transactions_and_workflows.sql) | [Week 12 Guide](docs/week_12_transactions_and_workflows.md) | [Week 12 Output](output/week_12_output.pdf) |
| **13** | Stored Procedures, Functions & Collections | [`week_13_procedures_and_functions.sql`](sql/week_13_procedures_and_functions.sql) | [Week 13 Guide](docs/week_13_procedures_and_functions.md) | [Week 13 Output](output/week_13_output.pdf) |
| **14** | Sequences, Triggers, Packages, Views & Indexes | [`week_14_sequences_triggers_and_packages.sql`](sql/week_14_sequences_triggers_and_packages.sql) | [Week 14 Guide](docs/week_14_packages_triggers_and_views.md) | [Week 14 Output](output/week_14_output.pdf) |
| **15** | System Integration, Testing & Final Reports | [`week_15_integration_testing_and_reports.sql`](sql/week_15_integration_testing_and_reports.sql) | [Week 15 Guide](docs/week_15_integration_testing_and_deployment.md) | [Week 15 Output](output/week_15_output.pdf) |

> **Full Formal Report:** Read [`docs/COMPLETE_PROJECT_DOCUMENTATION.md`](docs/COMPLETE_PROJECT_DOCUMENTATION.md) for the complete consolidated project specification, data dictionary, 3NF proof, and test matrix.

---

## How to Run (Oracle SQL\*Plus / SQLcl)

### 1. First-Time Schema Provisioning (DBA)
Run the commented DBA setup section in [`sql/week_04_oracle_setup_and_security.sql`](sql/week_04_oracle_setup_and_security.sql) inside `XEPDB1` (adjusting datafile path and passwords) to create tablespace `LIBRARY_TS` and the `LIB_ADMIN` schema owner.

### 2. Run the Entire 15-Week Implementation at Once
From inside the `sql/` directory:

```bash
cd sql
sqlplus LIB_ADMIN/<password>@localhost:1521/XEPDB1 @run_all.sql
```

### 3. Or Run Week-by-Week in Oracle SQL Developer / SQL\*Plus
Open each `.sql` file inside `sql/` in order (`week_01` through `week_15`) and press **F5 (Run Script)** in Oracle SQL Developer (or run `@week_XX_*.sql` in SQL\*Plus / SQLcl):

```sql
@week_05_ddl_tables_and_constraints.sql
@week_06_dml_sample_data.sql
@week_07_basic_queries_and_functions.sql
-- ...continue through @week_15_integration_testing_and_reports.sql
```

> **SQL Developer Tip:** Always use **Run Script (`F5`)** rather than *Run Statement (`Ctrl+Enter`)* when running a full weekly `.sql` file so `SET SERVEROUTPUT ON`, `SET DEFINE OFF`, PL/SQL `/` terminators, and multi-statement blocks execute cleanly from top to bottom.

> **Note:** Weeks `07`–`15` depend on the schema and sample dataset created in Weeks `05` and `06`. Week `15` depends on all objects compiled in Weeks `13` and `14`.

<hr>

<p align="center">
  <a href="https://frozenn.in">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/frozenofcl/Archive/main/frozen-dark.svg">
      <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/frozenofcl/Archive/main/frozen-light.svg">
      <img alt="Frozen" src="https://raw.githubusercontent.com/frozenofcl/Archive/main/frozen-light.svg">
    </picture>
  </a>
</p>

<hr>
