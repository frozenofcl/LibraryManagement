# Week 05: Core Tables & Constraints (DDL)

SQL: [week_05_ddl_tables_and_constraints.sql](../sql/week_05_ddl_tables_and_constraints.sql) | Output: [PDF](../output/week_05_output.pdf)

## DDL Commands

All DDL statements auto-commit in Oracle (`CREATE TABLE`, `ALTER TABLE`, `RENAME`, `TRUNCATE TABLE`, `DROP TABLE`).

## Table Creation Order

Tables are created parent-first so every foreign key points to an existing table (and dropped child-first when resetting):

1. Lookup & master tables: `CATEGORY`, `PUBLISHER`, `AUTHOR`, `MEMBER`, `APP_ROLE`, `LIBRARY_POLICY`
2. Catalog & copies: `BOOK`, `BOOK_AUTHOR`, `BOOK_COPY`
3. Accounts: `USER_ACCOUNT`
4. Circulation & fines: `BOOK_ISSUE`, `BOOK_RETURN`, `FINE`, `FINE_PAYMENT`

## Constraint Naming

- `PK_`: primary keys (e.g. `PK_BOOK_AUTHOR`)
- `UQ_`: unique keys (e.g. `UQ_COPY_ACCESSION`, `UQ_RETURN_ISSUE`, `UQ_USER_MEMBER`)
- `FK_`: foreign keys (e.g. `FK_ISSUE_COPY`)
- `CK_`: check constraints (e.g. `CK_ISSUE_DATES`, `CK_BOOK_PRICE`)

The script also runs a quick `ALTER TABLE` / `RENAME` / `TRUNCATE` / `DROP` test on a temporary `DDL_PRACTICE` table and checks `USER_TABLES` and `USER_CONSTRAINTS`.

Prev: [Week 04](week_04_oracle_environment_and_setup.md) | Next: [Week 06](week_06_dml_and_sample_data.md)
