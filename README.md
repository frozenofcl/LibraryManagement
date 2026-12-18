# Online Library Management System

Oracle SQL and PL/SQL implementation of a library management database, organized across 15 weekly modules for Oracle Database 21c XE (`XEPDB1`).

## Diagrams

![ER Diagram](diagrams/er_diagram.png)

Other formats: [Relational Schema (PNG)](diagrams/relational_schema.png) | [ER Diagram (SVG)](diagrams/er_diagram.svg) | [Relational Schema (SVG)](diagrams/relational_schema.svg) | [Mermaid Source](diagrams/erd.mmd)

## Weekly Modules

| Week | Topic | SQL | Notes | Output |
| :---: | :--- | :--- | :--- | :--- |
| 01 | Requirement analysis and SRS | [week_01_requirement_analysis.sql](sql/week_01_requirement_analysis.sql) | [Notes](docs/week_01_requirement_analysis.md) | [PDF](output/week_01_output.pdf) |
| 02 | Entities, attributes, three-schema architecture | [week_02_entities_and_attributes.sql](sql/week_02_entities_and_attributes.sql) | [Notes](docs/week_02_entities_and_database_architecture.md) | [PDF](output/week_02_output.pdf) |
| 03 | ER model and 3NF normalization | [week_03_er_model_and_normalization.sql](sql/week_03_er_model_and_normalization.sql) | [Notes](docs/week_03_er_model_and_normalization.md) | [PDF](output/week_03_output.pdf) |
| 04 | Oracle `XEPDB1` setup, tablespaces, users | [week_04_oracle_setup_and_security.sql](sql/week_04_oracle_setup_and_security.sql) | [Notes](docs/week_04_oracle_environment_and_setup.md) | [PDF](output/week_04_output.pdf) |
| 05 | Core tables and constraints (DDL) | [week_05_ddl_tables_and_constraints.sql](sql/week_05_ddl_tables_and_constraints.sql) | [Notes](docs/week_05_ddl_tables_and_constraints.md) | [PDF](output/week_05_output.pdf) |
| 06 | Sample data and DML transactions | [week_06_dml_sample_data.sql](sql/week_06_dml_sample_data.sql) | [Notes](docs/week_06_dml_and_sample_data.md) | [PDF](output/week_06_output.pdf) |
| 07 | Basic queries, operators, functions | [week_07_basic_queries_and_functions.sql](sql/week_07_basic_queries_and_functions.sql) | [Notes](docs/week_07_basic_queries_and_functions.md) | [PDF](output/week_07_output.pdf) |
| 08 | Aggregate functions and reports | [week_08_aggregate_queries_and_reports.sql](sql/week_08_aggregate_queries_and_reports.sql) | [Notes](docs/week_08_aggregate_queries_and_reports.md) | [PDF](output/week_08_output.pdf) |
| 09 | Joins, set operators, roles (DCL) | [week_09_joins_set_operations_and_dcl.sql](sql/week_09_joins_set_operations_and_dcl.sql) | [Notes](docs/week_09_joins_set_operations_and_dcl.md) | [PDF](output/week_09_output.pdf) |
| 10 | PL/SQL basics and control flow | [week_10_plsql_fundamentals.sql](sql/week_10_plsql_fundamentals.sql) | [Notes](docs/week_10_plsql_fundamentals.md) | [PDF](output/week_10_output.pdf) |
| 11 | Cursors and exception handling | [week_11_cursors_and_exceptions.sql](sql/week_11_cursors_and_exceptions.sql) | [Notes](docs/week_11_cursors_and_exceptions.md) | [PDF](output/week_11_output.pdf) |
| 12 | Transactions and circulation workflows | [week_12_transactions_and_workflows.sql](sql/week_12_transactions_and_workflows.sql) | [Notes](docs/week_12_transactions_and_workflows.md) | [PDF](output/week_12_output.pdf) |
| 13 | Procedures, functions, collections | [week_13_procedures_and_functions.sql](sql/week_13_procedures_and_functions.sql) | [Notes](docs/week_13_procedures_and_functions.md) | [PDF](output/week_13_output.pdf) |
| 14 | Sequences, triggers, packages, views, indexes | [week_14_sequences_triggers_and_packages.sql](sql/week_14_sequences_triggers_and_packages.sql) | [Notes](docs/week_14_packages_triggers_and_views.md) | [PDF](output/week_14_output.pdf) |
| 15 | Integration tests and final reports | [week_15_integration_testing_and_reports.sql](sql/week_15_integration_testing_and_reports.sql) | [Notes](docs/week_15_integration_testing_and_deployment.md) | [PDF](output/week_15_output.pdf) |

Full report: [COMPLETE_PROJECT_DOCUMENTATION.md](docs/COMPLETE_PROJECT_DOCUMENTATION.md)

## How to Run

1. Run the DBA setup section in [week_04_oracle_setup_and_security.sql](sql/week_04_oracle_setup_and_security.sql) once inside `XEPDB1` to create tablespace `LIBRARY_TS` and user `LIB_ADMIN`.
2. Run the combined script [library_management.sql](library_management.sql) directly in SQL Developer (**F5**) or SQL\*Plus, or run all 15 scripts from `sql/`:
   ```bash
   cd sql
   sqlplus LIB_ADMIN/<password>@localhost:1521/XEPDB1 @run_all.sql
   ```
3. Or open each file (`week_01` to `week_15`) in Oracle SQL Developer and press **F5** (Run Script), starting with `week_01` so session settings stay active.

Weeks 07 to 15 depend on the tables and sample rows from Weeks 05 and 06.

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
