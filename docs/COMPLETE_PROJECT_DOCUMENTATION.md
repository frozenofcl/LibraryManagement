# Online Library Management System: Project Documentation

Course: RDBMS and Oracle PL/SQL (`2526K33B`)
Database: Oracle Database 21c Express Edition (`XEPDB1`)

## Overview

This project models and builds a library database in Oracle SQL and PL/SQL across 15 weekly labs. It starts from requirements and ER design, moves through 3NF table definitions and sample data, and finishes with triggers, packages, views, and integration tests.

The schema has 14 core tables plus `MEMBER_AUDIT` (added in Week 14), backed by 14 sequences, 16 triggers, 2 packages (`PKG_CIRCULATION`, `PKG_REPORTS`), 3 reporting views, and 10 indexes.

## Contents

1. [Architecture](#1-architecture)
2. [System Scope & Business Rules](#2-system-scope--business-rules)
3. [ER Model & 3NF Normalization](#3-er-model--3nf-normalization)
4. [Data Dictionary](#4-data-dictionary)
5. [PL/SQL, Views, Indexes & Security](#5-plsql-views-indexes--security)
6. [Testing & Environment](#6-testing--environment)
7. [Weekly Index](#7-weekly-index)
8. [Future Work & References](#8-future-work--references)

## 1. Architecture

Key design choices:
- Separate catalog metadata (`BOOK`) from physical copies (`BOOK_COPY`) and multiple authors (`BOOK_AUTHOR`) so text is not duplicated.
- Enforce domain and referential integrity with `PK`, `FK`, `UQ`, `CK`, and `NOT NULL` constraints plus triggers.
- Lock rows with `SELECT ... FOR UPDATE` during issue/return transactions and prevent duplicate active loans using `UQ_ACTIVE_COPY_ISSUE`.
- Isolate schema objects under `LIB_ADMIN` inside tablespace `LIBRARY_TS` and grant access through `LIB_READ_ROLE` and `LIB_STAFF_ROLE`.

### Three-Schema Mapping

| Level | Focus | Oracle Objects |
| :--- | :--- | :--- |
| External | Read-only views for users and reports | `VW_AVAILABLE_BOOKS`, `VW_CURRENT_ISSUES`, `VW_FINE_BALANCE` |
| Conceptual | Tables, constraints, and PL/SQL logic | 14 core tables, `MEMBER_AUDIT`, triggers, packages |
| Internal | Storage and index structures | `LIBRARY_TS`, 9 `IDX_*` indexes, `UQ_ACTIVE_COPY_ISSUE` |

## 2. System Scope & Business Rules

### Actors

| Actor | Role |
| :--- | :--- |
| DBA | Creates `LIBRARY_TS`, schemas (`LIB_ADMIN`, `LIB_STAFF`, `LIB_VIEWER`), and manages backups |
| Admin | Maintains `APP_ROLE`, `USER_ACCOUNT`, and active rows in `LIBRARY_POLICY` |
| Librarian | Manages catalog, copies, member records, book issues/returns, and fine payments |
| Member | Searches available books and views own loan history and fine balance |

### Functional Modules

1. Catalog & Inventory: `CATEGORY`, `PUBLISHER`, `AUTHOR`, `BOOK`, `BOOK_AUTHOR`, `BOOK_COPY`
2. Members & Accounts: `MEMBER`, `APP_ROLE`, `USER_ACCOUNT`
3. Circulation & Policy: `LIBRARY_POLICY`, `BOOK_ISSUE`, `BOOK_RETURN`
4. Fines & Payments: `FINE`, `FINE_PAYMENT`
5. Audit & Reporting: `MEMBER_AUDIT`, views, `PKG_REPORTS`

### Business Rules

- Only `ACTIVE` members and `AVAILABLE` copies can be used in a new loan.
- One physical copy (`COPY_ID`) can only have one active `ISSUED` row at a time.
- `BOOK_ISSUE.DUE_DATE >= BOOK_ISSUE.ISSUE_DATE`.
- `BOOK.PRICE` must be greater than `0` (checked by `TRG_BOOK_PRICE_CHECK`).
- Total `FINE_PAYMENT.AMOUNT` for a fine cannot exceed `FINE.AMOUNT` (checked by `TRG_PAYMENT_VALIDATE`).
- Parent rows with child records (`MEMBER`, `BOOK`, `BOOK_ISSUE`) cannot be deleted (`ORA-02292`).

## 3. ER Model & 3NF Normalization

![ER Diagram](../diagrams/er_diagram.png)

Sources: [`diagrams/er_diagram.svg`](../diagrams/er_diagram.svg) | [`diagrams/erd.mmd`](../diagrams/erd.mmd)

### Relationships

| Parent | Child | Cardinality | Foreign Key |
| :--- | :--- | :---: | :--- |
| `CATEGORY` | `BOOK` | `1:N` | `BOOK.CATEGORY_ID` |
| `PUBLISHER` | `BOOK` | `1:N` | `BOOK.PUBLISHER_ID` |
| `BOOK` | `BOOK_AUTHOR` | `1:N` | `BOOK_AUTHOR.BOOK_ID` |
| `AUTHOR` | `BOOK_AUTHOR` | `1:N` | `BOOK_AUTHOR.AUTHOR_ID` |
| `BOOK` | `BOOK_COPY` | `1:N` | `BOOK_COPY.BOOK_ID` |
| `BOOK_COPY` | `BOOK_ISSUE` | `1:N` | `BOOK_ISSUE.COPY_ID` |
| `MEMBER` | `BOOK_ISSUE` | `1:N` | `BOOK_ISSUE.MEMBER_ID` |
| `MEMBER` | `USER_ACCOUNT` | `0..1:0..1` | `USER_ACCOUNT.MEMBER_ID` |
| `APP_ROLE` | `USER_ACCOUNT` | `1:N` | `USER_ACCOUNT.ROLE_ID` |
| `USER_ACCOUNT` | `BOOK_ISSUE` | `1:N` | `BOOK_ISSUE.ISSUED_BY` |
| `USER_ACCOUNT` | `BOOK_RETURN` | `1:N` | `BOOK_RETURN.RECEIVED_BY` |
| `USER_ACCOUNT` | `FINE_PAYMENT` | `1:N` | `FINE_PAYMENT.RECEIVED_BY` |
| `BOOK_ISSUE` | `BOOK_RETURN` | `1:0..1` | `BOOK_RETURN.ISSUE_ID` |
| `BOOK_ISSUE` | `FINE` | `1:0..1` | `FINE.ISSUE_ID` |
| `FINE` | `FINE_PAYMENT` | `1:N` | `FINE_PAYMENT.FINE_ID` |

### Normalization Summary

- 1NF: Split member names into `FIRST_NAME` and `LAST_NAME`; moved repeating authors to `BOOK_AUTHOR`, copies to `BOOK_COPY`, and installments to `FINE_PAYMENT`.
- 2NF: In `BOOK_AUTHOR(BOOK_ID, AUTHOR_ID)`, non-key columns stay in `BOOK` and `AUTHOR`, leaving no partial dependencies.
- 3NF: Moved transitive lookups into `CATEGORY`, `PUBLISHER`, `APP_ROLE`, and `LIBRARY_POLICY`, and kept `BOOK_RETURN`, `FINE`, and `FINE_PAYMENT` as separate tables.

![Relational Schema](../diagrams/relational_schema.png)

## 4. Data Dictionary

### `CATEGORY`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `CATEGORY_ID` | `NUMBER(10)` | No | `PK_CATEGORY` | Primary key |
| `CATEGORY_NAME` | `VARCHAR2(100)` | No | `UQ_CATEGORY_NAME` | Subject name |
| `DESCRIPTION` | `VARCHAR2(500)` | Yes | - | Summary |

### `PUBLISHER`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `PUBLISHER_ID` | `NUMBER(10)` | No | `PK_PUBLISHER` | Primary key |
| `PUBLISHER_NAME` | `VARCHAR2(150)` | No | `UQ_PUBLISHER_NAME` | Publisher name |
| `EMAIL` | `VARCHAR2(120)` | Yes | `UQ_PUBLISHER_EMAIL` | Contact email |
| `PHONE` | `VARCHAR2(20)` | Yes | - | Phone number |
| `ADDRESS` | `VARCHAR2(300)` | Yes | - | Address |

### `AUTHOR`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `AUTHOR_ID` | `NUMBER(10)` | No | `PK_AUTHOR` | Primary key |
| `AUTHOR_NAME` | `VARCHAR2(150)` | No | - | Full name |
| `EMAIL` | `VARCHAR2(120)` | Yes | `UQ_AUTHOR_EMAIL` | Contact email |
| `COUNTRY` | `VARCHAR2(80)` | Yes | - | Country |
| `BIOGRAPHY` | `VARCHAR2(500)` | Yes | - | Short bio |

### `BOOK`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `BOOK_ID` | `NUMBER(10)` | No | `PK_BOOK` | Primary key |
| `ISBN` | `VARCHAR2(20)` | No | `UQ_BOOK_ISBN` | ISBN-10/13 |
| `TITLE` | `VARCHAR2(250)` | No | - | Book title |
| `EDITION` | `VARCHAR2(30)` | Yes | - | Edition |
| `PUBLICATION_YEAR` | `NUMBER(4)` | Yes | `CK_BOOK_YEAR` (`1450..2100`) | Year published |
| `LANGUAGE` | `VARCHAR2(40)` | Yes | `DEFAULT 'English'` | Language |
| `PRICE` | `NUMBER(8,2)` | No | `CK_BOOK_PRICE` (`>= 0`) | Replacement price |
| `CATEGORY_ID` | `NUMBER(10)` | No | `FK_BOOK_CATEGORY` | References `CATEGORY` |
| `PUBLISHER_ID` | `NUMBER(10)` | Yes | `FK_BOOK_PUBLISHER` | References `PUBLISHER` |
| `DESCRIPTION` | `VARCHAR2(1000)` | Yes | - | Synopsis |

### `BOOK_AUTHOR`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `BOOK_ID` | `NUMBER(10)` | No | `PK_BOOK_AUTHOR`, `FK_BA_BOOK` | References `BOOK` |
| `AUTHOR_ID` | `NUMBER(10)` | No | `PK_BOOK_AUTHOR`, `FK_BA_AUTHOR` | References `AUTHOR` |

### `BOOK_COPY`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `COPY_ID` | `NUMBER(10)` | No | `PK_BOOK_COPY` | Primary key |
| `BOOK_ID` | `NUMBER(10)` | No | `FK_COPY_BOOK` | References `BOOK` |
| `ACCESSION_NO` | `VARCHAR2(40)` | No | `UQ_COPY_ACCESSION` | Barcode / accession ID |
| `LOCATION_CODE` | `VARCHAR2(50)` | Yes | - | Shelf rack |
| `COPY_STATUS` | `VARCHAR2(15)` | No | `CK_COPY_STATUS` (`AVAILABLE`, `ISSUED`, `DAMAGED`, `LOST`, `WITHDRAWN`) | Physical state |
| `ACQUIRED_DATE` | `DATE` | Yes | `DEFAULT SYSDATE` | Acquired date |

### `MEMBER`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `MEMBER_ID` | `NUMBER(10)` | No | `PK_MEMBER` | Primary key |
| `MEMBER_NO` | `VARCHAR2(30)` | No | `UQ_MEMBER_NO` | College ID (e.g. `24CT001`) |
| `FIRST_NAME` | `VARCHAR2(80)` | No | - | Given name |
| `LAST_NAME` | `VARCHAR2(80)` | Yes | - | Family name |
| `MEMBER_TYPE` | `VARCHAR2(20)` | No | `CK_MEMBER_TYPE` (`STUDENT`, `FACULTY`, `STAFF`) | Member type |
| `DEPARTMENT` | `VARCHAR2(100)` | Yes | - | Department |
| `EMAIL` | `VARCHAR2(120)` | Yes | `UQ_MEMBER_EMAIL` | Email address |
| `PHONE` | `VARCHAR2(20)` | Yes | - | Phone number |
| `ADDRESS` | `VARCHAR2(250)` | Yes | - | Address |
| `JOIN_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Join date |
| `STATUS` | `VARCHAR2(15)` | No | `CK_MEMBER_STATUS` (`ACTIVE`, `SUSPENDED`, `INACTIVE`) | Loan eligibility |

### `APP_ROLE`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `ROLE_ID` | `NUMBER(10)` | No | `PK_APP_ROLE` | Primary key |
| `ROLE_NAME` | `VARCHAR2(30)` | No | `UQ_APP_ROLE_NAME`, `CK_APP_ROLE_NAME` (`ADMIN`, `LIBRARIAN`, `MEMBER`) | Role name |
| `DESCRIPTION` | `VARCHAR2(200)` | Yes | - | Role notes |

### `USER_ACCOUNT`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `USER_ID` | `NUMBER(10)` | No | `PK_USER_ACCOUNT` | Primary key |
| `USERNAME` | `VARCHAR2(50)` | No | `UQ_USERNAME` | Login username |
| `PASSWORD_HASH` | `VARCHAR2(250)` | No | - | Password hash |
| `ROLE_ID` | `NUMBER(10)` | No | `FK_USER_ROLE` | References `APP_ROLE` |
| `MEMBER_ID` | `NUMBER(10)` | Yes | `UQ_USER_MEMBER`, `FK_USER_MEMBER` | Optional 1:1 link to `MEMBER` |
| `ACCOUNT_STATUS` | `VARCHAR2(15)` | No | `CK_USER_STATUS` (`ACTIVE`, `DISABLED`, `LOCKED`) | Account state |
| `CREATED_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Created date |

### `LIBRARY_POLICY`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `POLICY_ID` | `NUMBER(10)` | No | `PK_LIBRARY_POLICY` | Primary key |
| `POLICY_NAME` | `VARCHAR2(100)` | No | - | Policy name |
| `LOAN_DAYS` | `NUMBER(3)` | No | `CK_POLICY_LOAN_DAYS` (`> 0`) | Standard loan window |
| `MAX_ACTIVE_LOANS` | `NUMBER(3)` | No | `CK_POLICY_MAX_LOANS` (`> 0`) | Max open loans per member |
| `FINE_PER_DAY` | `NUMBER(8,2)` | No | `CK_POLICY_FINE` (`>= 0`) | Daily late fee |
| `MAX_RENEWALS` | `NUMBER(2)` | No | `CK_POLICY_RENEWALS` (`>= 0`) | Max renewals per loan |
| `EFFECTIVE_FROM` | `DATE` | No | `DEFAULT SYSDATE` | Start date |
| `ACTIVE_FLAG` | `CHAR(1)` | No | `CK_POLICY_ACTIVE` (`Y`, `N`) | Active flag |

### `BOOK_ISSUE`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `ISSUE_ID` | `NUMBER(10)` | No | `PK_BOOK_ISSUE` | Primary key |
| `MEMBER_ID` | `NUMBER(10)` | No | `FK_ISSUE_MEMBER` | References `MEMBER` |
| `COPY_ID` | `NUMBER(10)` | No | `FK_ISSUE_COPY` | References `BOOK_COPY` |
| `ISSUE_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Issue date |
| `DUE_DATE` | `DATE` | No | `CK_ISSUE_DATES` (`>= ISSUE_DATE`) | Due date |
| `ISSUED_BY` | `NUMBER(10)` | No | `FK_ISSUE_STAFF` | Staff `USER_ACCOUNT` |
| `ISSUE_STATUS` | `VARCHAR2(15)` | No | `CK_ISSUE_STATUS` (`ISSUED`, `RETURNED`, `LOST`) | Loan status |
| `RENEWAL_COUNT` | `NUMBER(2)` | No | `CK_ISSUE_RENEWALS` (`>= 0`) | Renewals used |

### `BOOK_RETURN`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `RETURN_ID` | `NUMBER(10)` | No | `PK_BOOK_RETURN` | Primary key |
| `ISSUE_ID` | `NUMBER(10)` | No | `UQ_RETURN_ISSUE`, `FK_RETURN_ISSUE` | References `BOOK_ISSUE` |
| `RETURN_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Return date |
| `RECEIVED_BY` | `NUMBER(10)` | No | `FK_RETURN_STAFF` | Staff `USER_ACCOUNT` |
| `COPY_CONDITION` | `VARCHAR2(15)` | No | `CK_RETURN_CONDITION` (`GOOD`, `DAMAGED`, `LOST`) | Condition on return |
| `REMARKS` | `VARCHAR2(500)` | Yes | - | Return notes |

### `FINE`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `FINE_ID` | `NUMBER(10)` | No | `PK_FINE` | Primary key |
| `ISSUE_ID` | `NUMBER(10)` | No | `UQ_FINE_ISSUE`, `FK_FINE_ISSUE` | References `BOOK_ISSUE` |
| `ASSESSED_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Assessment date |
| `OVERDUE_DAYS` | `NUMBER(5)` | No | `CK_FINE_DAYS` (`>= 0`) | Days overdue |
| `AMOUNT` | `NUMBER(10,2)` | No | `CK_FINE_AMOUNT` (`>= 0`) | Fine amount |
| `FINE_STATUS` | `VARCHAR2(15)` | No | `CK_FINE_STATUS` (`UNPAID`, `PARTIAL`, `PAID`, `WAIVED`) | Payment status |

### `FINE_PAYMENT`
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `PAYMENT_ID` | `NUMBER(10)` | No | `PK_FINE_PAYMENT` | Primary key |
| `FINE_ID` | `NUMBER(10)` | No | `FK_PAYMENT_FINE` | References `FINE` |
| `PAYMENT_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Payment date |
| `AMOUNT` | `NUMBER(10,2)` | No | `CK_PAYMENT_AMOUNT` (`> 0`) | Paid amount |
| `PAYMENT_MODE` | `VARCHAR2(20)` | No | `CK_PAYMENT_MODE` (`CASH`, `CARD`, `UPI`, `BANK`, `OTHER`) | Payment mode |
| `REFERENCE_NO` | `VARCHAR2(80)` | Yes | - | Receipt / UPI ID |
| `RECEIVED_BY` | `NUMBER(10)` | No | `FK_PAYMENT_STAFF` | Staff `USER_ACCOUNT` |

### `MEMBER_AUDIT` (Week 14)
| Column | Type | Null | Constraints | Notes |
| :--- | :--- | :---: | :--- | :--- |
| `AUDIT_ID` | `NUMBER(10)` | No | `PK_MEMBER_AUDIT` | From `SEQ_MEMBER_AUDIT` |
| `MEMBER_ID` | `NUMBER(10)` | Yes | - | Target `MEMBER_ID` |
| `ACTION_TYPE` | `VARCHAR2(10)` | Yes | - | `UPDATE` |
| `OLD_STATUS` | `VARCHAR2(15)` | Yes | - | Previous status |
| `NEW_STATUS` | `VARCHAR2(15)` | Yes | - | Updated status |
| `ACTION_DATE` | `DATE` | Yes | `DEFAULT SYSDATE` | Timestamp |
| `ACTION_USER` | `VARCHAR2(30)` | Yes | - | Oracle `USER` |

## 5. PL/SQL, Views, Indexes & Security

- Sequences & ID triggers: 14 sequences (`SEQ_CATEGORY` through `SEQ_PAYMENT`, `SEQ_MEMBER_AUDIT`) and 13 `BEFORE INSERT` triggers fill primary keys when `NULL` is passed.
- Triggers:
  - `TRG_MEMBER_AUDIT`: logs `MEMBER.STATUS` updates into `MEMBER_AUDIT`.
  - `TRG_BOOK_PRICE_CHECK`: blocks book prices `<= 0` (`ORA-20019`).
  - `TRG_PAYMENT_VALIDATE`: compound trigger that checks cumulative `FINE_PAYMENT` totals per fine in `AFTER STATEMENT` (`ORA-20020`) without triggering `ORA-04091`.
- Packages:
  - `PKG_CIRCULATION`: `ISSUE_BOOK`, `RENEW_BOOK`, `RETURN_BOOK`, `PAY_FINE`
  - `PKG_REPORTS`: `SHOW_OVERDUE_BOOKS`, `SHOW_INVENTORY_SUMMARY`, `SHOW_MEMBER_LOANS`
- Views: `VW_AVAILABLE_BOOKS`, `VW_CURRENT_ISSUES`, `VW_FINE_BALANCE`.
- Indexes: 9 B-tree indexes (`IDX_*`) plus `UQ_ACTIVE_COPY_ISSUE` on `BOOK_ISSUE (CASE WHEN ISSUE_STATUS = 'ISSUED' THEN COPY_ID END)` to allow at most one open loan per copy.
- Security: `LIB_ADMIN` owns the schema; `LIB_STAFF` and `LIB_VIEWER` get privileges via `LIB_STAFF_ROLE` and `LIB_READ_ROLE`.

## 6. Testing & Environment

Tested on Oracle Database 21c XE (`XEPDB1`) using Oracle SQL Developer (`F5`).

Running [`week_15_integration_testing_and_reports.sql`](../sql/week_15_integration_testing_and_reports.sql) checks:
- No invalid objects in `USER_OBJECTS` and no disabled constraints in `USER_CONSTRAINTS`.
- No duplicate values in `MEMBER_NO`, `ACCESSION_NO`, `ISBN`, or multiple active loans per copy.
- Negative tests reject zero book price (`ORA-20019`), overpayment (`ORA-20020`), double issue (`ORA-20031`), and suspended member borrowing (`ORA-20030`).
- Live issue -> renew -> return workflow via `PKG_CIRCULATION` and status logging in `MEMBER_AUDIT`.

## 7. Weekly Index

| Week | Topic | SQL | Notes | Output |
| :---: | :--- | :--- | :--- | :--- |
| 01 | Requirement analysis and SRS | [week_01_requirement_analysis.sql](../sql/week_01_requirement_analysis.sql) | [Notes](week_01_requirement_analysis.md) | [PDF](../output/week_01_output.pdf) |
| 02 | Entities, attributes, three-schema architecture | [week_02_entities_and_attributes.sql](../sql/week_02_entities_and_attributes.sql) | [Notes](week_02_entities_and_database_architecture.md) | [PDF](../output/week_02_output.pdf) |
| 03 | ER model and 3NF normalization | [week_03_er_model_and_normalization.sql](../sql/week_03_er_model_and_normalization.sql) | [Notes](week_03_er_model_and_normalization.md) | [PDF](../output/week_03_output.pdf) |
| 04 | Oracle `XEPDB1` setup, tablespaces, users | [week_04_oracle_setup_and_security.sql](../sql/week_04_oracle_setup_and_security.sql) | [Notes](week_04_oracle_environment_and_setup.md) | [PDF](../output/week_04_output.pdf) |
| 05 | Core tables and constraints (DDL) | [week_05_ddl_tables_and_constraints.sql](../sql/week_05_ddl_tables_and_constraints.sql) | [Notes](week_05_ddl_tables_and_constraints.md) | [PDF](../output/week_05_output.pdf) |
| 06 | Sample data and DML transactions | [week_06_dml_sample_data.sql](../sql/week_06_dml_sample_data.sql) | [Notes](week_06_dml_and_sample_data.md) | [PDF](../output/week_06_output.pdf) |
| 07 | Basic queries, operators, functions | [week_07_basic_queries_and_functions.sql](../sql/week_07_basic_queries_and_functions.sql) | [Notes](week_07_basic_queries_and_functions.md) | [PDF](../output/week_07_output.pdf) |
| 08 | Aggregate functions and reports | [week_08_aggregate_queries_and_reports.sql](../sql/week_08_aggregate_queries_and_reports.sql) | [Notes](week_08_aggregate_queries_and_reports.md) | [PDF](../output/week_08_output.pdf) |
| 09 | Joins, set operators, roles (DCL) | [week_09_joins_set_operations_and_dcl.sql](../sql/week_09_joins_set_operations_and_dcl.sql) | [Notes](week_09_joins_set_operations_and_dcl.md) | [PDF](../output/week_09_output.pdf) |
| 10 | PL/SQL basics and control flow | [week_10_plsql_fundamentals.sql](../sql/week_10_plsql_fundamentals.sql) | [Notes](week_10_plsql_fundamentals.md) | [PDF](../output/week_10_output.pdf) |
| 11 | Cursors and exception handling | [week_11_cursors_and_exceptions.sql](../sql/week_11_cursors_and_exceptions.sql) | [Notes](week_11_cursors_and_exceptions.md) | [PDF](../output/week_11_output.pdf) |
| 12 | Transactions and circulation workflows | [week_12_transactions_and_workflows.sql](../sql/week_12_transactions_and_workflows.sql) | [Notes](week_12_transactions_and_workflows.md) | [PDF](../output/week_12_output.pdf) |
| 13 | Procedures, functions, collections | [week_13_procedures_and_functions.sql](../sql/week_13_procedures_and_functions.sql) | [Notes](week_13_procedures_and_functions.md) | [PDF](../output/week_13_output.pdf) |
| 14 | Sequences, triggers, packages, views, indexes | [week_14_sequences_triggers_and_packages.sql](../sql/week_14_sequences_triggers_and_packages.sql) | [Notes](week_14_packages_triggers_and_views.md) | [PDF](../output/week_14_output.pdf) |
| 15 | Integration tests and final reports | [week_15_integration_testing_and_reports.sql](../sql/week_15_integration_testing_and_reports.sql) | [Notes](week_15_integration_testing_and_deployment.md) | [PDF](../output/week_15_output.pdf) |

## 8. Future Work & References

### Possible Additions
- Expose `PKG_CIRCULATION` through ORDS or a REST backend.
- Add a `BOOK_RESERVATION` hold queue for books with zero available copies.
- Schedule due-date reminders using `DBMS_SCHEDULER`.

### References
1. R. Elmasri & S. B. Navathe, *Fundamentals of Database Systems*, Pearson.
2. A. Silberschatz, H. F. Korth & S. Sudarshan, *Database System Concepts*, McGraw-Hill.
3. Oracle Database 21c SQL Language Reference.
4. Oracle Database 21c PL/SQL Language Reference.
5. Oracle Database 21c Security Guide.
