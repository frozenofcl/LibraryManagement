# Online Library Management System — Complete Project Documentation

**Relational Database Design, Oracle SQL & PL/SQL Implementation**  
**Course:** RDBMS and Oracle PL/SQL (`2526K33B`)  
**Target Environment:** Oracle Database 21c Express Edition (`XEPDB1`) / Oracle 9i–21c SQL\*Plus & SQLcl

---

## Abstract

Academic libraries manage thousands of interconnected catalog records, physical copy inventories, member profiles, borrowing transactions, returns, and overdue fine ledgers. Manual registers and unnormalized spreadsheets routinely suffer from redundant catalog data, double-issued copies, inconsistent fine arithmetic, and weak access control.

The **Online Library Management System** resolves these challenges using a **Third Normal Form (3NF)** relational architecture built on **Oracle SQL and PL/SQL**. The database consists of **14 normalized core tables** plus **1 trigger-driven audit table (`MEMBER_AUDIT`)**, backed by explicit `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, and `CHECK` constraints. Business logic—including borrowing eligibility checks, policy-governed due dates and renewals, automated fine assessment, cumulative payment validation, and copy status synchronization—is enforced directly inside the database via **14 sequences**, **16 triggers** (including an `ORA-04091`-safe `COMPOUND TRIGGER`), **stored functions and procedures**, **2 modular packages (`PKG_CIRCULATION`, `PKG_REPORTS`)**, **3 reporting views**, and **10 indexes** (including a function-based unique index preventing concurrent double-loans).

The system was structured across **15 progressive weekly modules**, moving systematically from requirement analysis and ER modeling to DDL, DML, analytical SQL, database security (RBAC), PL/SQL programming, integration testing, and final documentation.

---

## Table of Contents

1. [Introduction to DBMS & Three-Schema Architecture](#1-introduction-to-dbms--three-schema-architecture)
2. [System Analysis & Software Requirement Specification](#2-system-analysis--software-requirement-specification)
3. [Entity-Relationship Diagram & 3NF Normalization](#3-entity-relationship-diagram--3nf-normalization)
4. [Complete Data Dictionary (15 Oracle Tables)](#4-complete-data-dictionary-15-oracle-tables)
5. [PL/SQL Automation, Security & Indexing Architecture](#5-plsql-automation-security--indexing-architecture)
6. [Testing Matrix, Requirements & Deployment Guide](#6-testing-matrix-requirements--deployment-guide)
7. [15-Week Implementation, Documentation & Output Index](#7-15-week-implementation-documentation--output-index)
8. [Conclusion, Future Enhancements & References](#8-conclusion-future-enhancements--references)

---

## 1. Introduction to DBMS & Three-Schema Architecture

### 1.1 Advantages of the Relational DBMS Approach
1. **Redundancy Control:** Normalizing authors (`BOOK_AUTHOR`), publishers, categories, and physical copies (`BOOK_COPY`) eliminates duplicate bibliographic text.
2. **Enforced Data Integrity:** Declarative constraints (`PK`, `FK`, `UQ`, `CK`, `NN`) and triggers stop invalid records at the engine boundary.
3. **Concurrent Transaction Safety:** `ACID` transactions, `SELECT ... FOR UPDATE` row locks, and `UQ_ACTIVE_COPY_ISSUE` prevent race conditions.
4. **Role-Based Security:** Dedicated tablespaces, schema isolation (`LIB_ADMIN`), and Oracle roles (`LIB_STAFF_ROLE`, `LIB_READ_ROLE`) enforce least privilege.

### 1.2 ANSI/SPARC Three-Schema Mapping

| Architecture Level | Abstraction Focus | Implemented Oracle Artifacts |
| :--- | :--- | :--- |
| **External (View Level)** | Role-specific read models hiding internal tables/columns | `VW_AVAILABLE_BOOKS`, `VW_CURRENT_ISSUES`, `VW_FINE_BALANCE` |
| **Conceptual (Logical Level)** | Community schema: entities, columns, types & integrity rules | 14 Core Tables + `MEMBER_AUDIT` + Constraints + Packages |
| **Internal (Physical Level)** | Physical storage structures, tablespaces & B-tree indexes | `LIBRARY_TS` datafile, 9 `IDX_*` indexes, `UQ_ACTIVE_COPY_ISSUE` |

### 1.3 Data Independence
- **Logical Data Independence:** Modifying conceptual tables (e.g., adding columns to `BOOK_ISSUE`) leaves reporting views and external applications insulated (`External ↔ Conceptual`).
- **Physical Data Independence:** Adding/rebuilding indexes or moving segments across tablespaces leaves SQL queries and PL/SQL packages unchanged (`Internal ↔ Conceptual`).

---

## 2. System Analysis & Software Requirement Specification

### 2.1 System Actors

| Actor | Responsibilities |
| :--- | :--- |
| **Database Administrator (DBA)** | Provisions `LIBRARY_TS` tablespace in `XEPDB1`, manages Oracle users, roles, backups & recovery |
| **System Administrator** | Configures `APP_ROLE`, `USER_ACCOUNT`, and active `LIBRARY_POLICY` rules |
| **Librarian** | Maintains catalog & `BOOK_COPY` inventory, registers members, processes issues/returns & collects fines |
| **Student / Faculty (`MEMBER`)** | Searches catalog availability, views personal loan history and outstanding fine balances |

### 2.2 Functional Requirements & Modules
1. **Catalog & Physical Inventory:** Manage `CATEGORY`, `PUBLISHER`, `AUTHOR`, `BOOK`, `BOOK_AUTHOR` (M:N), and `BOOK_COPY` (individual accession tracking).
2. **Member & Portal Security:** Maintain `MEMBER` profiles optionally linked (`0..1 : 0..1`) to `USER_ACCOUNT` logins governed by `APP_ROLE`.
3. **Policy-Driven Circulation:** Enforce `LIBRARY_POLICY` (`LOAN_DAYS`, `MAX_ACTIVE_LOANS`, `MAX_RENEWALS`, `FINE_PER_DAY`) across `BOOK_ISSUE` and `BOOK_RETURN`.
4. **Fine Ledger & Payments:** Automatically assess overdue penalties in `FINE` and accept full or partial settlements in `FINE_PAYMENT`.
5. **Auditing & Analytics:** Track `MEMBER` status transitions in `MEMBER_AUDIT` and generate live reports via views and `PKG_REPORTS`.

### 2.3 Core Business Rules
- Only **`ACTIVE`** members and **`AVAILABLE`** physical copies can participate in a new loan.
- A physical copy (`COPY_ID`) may have at most **one active `'ISSUED'` loan** at a time.
- `BOOK_ISSUE.DUE_DATE` must always be greater than or equal to `BOOK_ISSUE.ISSUE_DATE`.
- Book price must be strictly positive (`> 0` enforced by `TRG_BOOK_PRICE_CHECK`).
- Cumulative `FINE_PAYMENT.AMOUNT` entries for a fine cannot exceed `FINE.AMOUNT` (enforced by `TRG_PAYMENT_VALIDATE`).
- Historical member and loan rows cannot be deleted while referenced by child records (`ORA-02292`).

---

## 3. Entity-Relationship Diagram & 3NF Normalization

### 3.1 Entity-Relationship Diagram (Chen-Hybrid Notation)

![Online Library Management System ER Diagram](../diagrams/er_diagram.png)

*Editable vector and Mermaid sources: [`diagrams/er_diagram.svg`](../diagrams/er_diagram.svg) • [`diagrams/erd.mmd`](../diagrams/erd.mmd)*

### 3.2 Relationship & Cardinality Matrix

| Parent Entity | Child Entity | Cardinality | Relationship | Foreign Key |
| :--- | :--- | :---: | :--- | :--- |
| `CATEGORY` | `BOOK` | `1 : N` | Classifies | `BOOK.CATEGORY_ID` |
| `PUBLISHER` | `BOOK` | `1 : N` | Publishes | `BOOK.PUBLISHER_ID` |
| `BOOK` | `BOOK_AUTHOR` | `1 : N` | Written By | `BOOK_AUTHOR.BOOK_ID` |
| `AUTHOR` | `BOOK_AUTHOR` | `1 : N` | Authored | `BOOK_AUTHOR.AUTHOR_ID` |
| `BOOK` | `BOOK_COPY` | `1 : N` | Has Copy | `BOOK_COPY.BOOK_ID` |
| `BOOK_COPY` | `BOOK_ISSUE` | `1 : N` | Issued In | `BOOK_ISSUE.COPY_ID` |
| `MEMBER` | `BOOK_ISSUE` | `1 : N` | Borrows | `BOOK_ISSUE.MEMBER_ID` |
| `MEMBER` | `USER_ACCOUNT` | `0..1 : 0..1` | Has Account | `USER_ACCOUNT.MEMBER_ID` |
| `APP_ROLE` | `USER_ACCOUNT` | `1 : N` | Role Of | `USER_ACCOUNT.ROLE_ID` |
| `USER_ACCOUNT` | `BOOK_ISSUE` | `1 : N` | Issued By | `BOOK_ISSUE.ISSUED_BY` |
| `USER_ACCOUNT` | `BOOK_RETURN` | `1 : N` | Received By | `BOOK_RETURN.RECEIVED_BY` |
| `USER_ACCOUNT` | `FINE_PAYMENT` | `1 : N` | Collected By | `FINE_PAYMENT.RECEIVED_BY` |
| `BOOK_ISSUE` | `BOOK_RETURN` | `1 : 0..1` | Returned Via | `BOOK_RETURN.ISSUE_ID` |
| `BOOK_ISSUE` | `FINE` | `1 : 0..1` | Incurs | `FINE.ISSUE_ID` |
| `FINE` | `FINE_PAYMENT` | `1 : N` | Settled By | `FINE_PAYMENT.FINE_ID` |

### 3.3 Normalization Proof (UNF → 1NF → 2NF → 3NF)

1. **First Normal Form (1NF):** Eliminates non-atomic and repeating attributes. Full member names become atomic (`FIRST_NAME`, `LAST_NAME`), multi-author strings move to `BOOK_AUTHOR`, multi-copy counts expand into `BOOK_COPY` rows, and partial installments move into `FINE_PAYMENT`.
2. **Second Normal Form (2NF):** Eliminates partial dependencies on composite keys. In `BOOK_AUTHOR(BOOK_ID, AUTHOR_ID)`, all descriptive attributes live strictly on `BOOK` (`BOOK_ID`) or `AUTHOR` (`AUTHOR_ID`).
3. **Third Normal Form (3NF):** Eliminates transitive dependencies (`A → B → C`). Lookup attributes are isolated into `CATEGORY`, `PUBLISHER`, `APP_ROLE`, and `LIBRARY_POLICY`, while return events (`BOOK_RETURN`), fine assessments (`FINE`), and cash/UPI receipts (`FINE_PAYMENT`) occupy independent relations.

### 3.4 3NF Relational Schema Diagram (Crow's Foot Notation)

![Online Library Management System 3NF Relational Schema](../diagrams/relational_schema.png)

---

## 4. Complete Data Dictionary (15 Oracle Tables)

### 4.1 `CATEGORY`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `CATEGORY_ID` | `NUMBER(10)` | No | `PK_CATEGORY` | Surrogate primary key |
| `CATEGORY_NAME` | `VARCHAR2(100)` | No | `UQ_CATEGORY_NAME` | Subject classification name |
| `DESCRIPTION` | `VARCHAR2(500)` | Yes | — | Category summary |

### 4.2 `PUBLISHER`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `PUBLISHER_ID` | `NUMBER(10)` | No | `PK_PUBLISHER` | Surrogate primary key |
| `PUBLISHER_NAME` | `VARCHAR2(150)` | No | `UQ_PUBLISHER_NAME` | Official publisher name |
| `EMAIL` | `VARCHAR2(120)` | Yes | `UQ_PUBLISHER_EMAIL` | Publisher contact email |
| `PHONE` | `VARCHAR2(20)` | Yes | — | Telephone number |
| `ADDRESS` | `VARCHAR2(300)` | Yes | — | Office address |

### 4.3 `AUTHOR`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `AUTHOR_ID` | `NUMBER(10)` | No | `PK_AUTHOR` | Surrogate primary key |
| `AUTHOR_NAME` | `VARCHAR2(150)` | No | — | Full author name |
| `EMAIL` | `VARCHAR2(120)` | Yes | `UQ_AUTHOR_EMAIL` | Author contact email |
| `COUNTRY` | `VARCHAR2(80)` | Yes | — | Country of origin |
| `BIOGRAPHY` | `VARCHAR2(500)` | Yes | — | Author background notes |

### 4.4 `BOOK`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `BOOK_ID` | `NUMBER(10)` | No | `PK_BOOK` | Surrogate catalog key |
| `ISBN` | `VARCHAR2(20)` | No | `UQ_BOOK_ISBN` | Unique ISBN-10/13 identifier |
| `TITLE` | `VARCHAR2(250)` | No | — | Book title |
| `EDITION` | `VARCHAR2(30)` | Yes | — | Edition label |
| `PUBLICATION_YEAR` | `NUMBER(4)` | Yes | `CK_BOOK_YEAR (1450..2100)` | Year published |
| `LANGUAGE` | `VARCHAR2(40)` | Yes | `DEFAULT 'English'` | Language |
| `PRICE` | `NUMBER(8,2)` | No | `CK_BOOK_PRICE (>= 0)` | Unit replacement cost |
| `CATEGORY_ID` | `NUMBER(10)` | No | `FK_BOOK_CATEGORY` | References `CATEGORY` |
| `PUBLISHER_ID` | `NUMBER(10)` | Yes | `FK_BOOK_PUBLISHER` | References `PUBLISHER` |
| `DESCRIPTION` | `VARCHAR2(1000)` | Yes | — | Catalog synopsis |

### 4.5 `BOOK_AUTHOR`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `BOOK_ID` | `NUMBER(10)` | No | `PK_BOOK_AUTHOR`, `FK_BA_BOOK` | References `BOOK` |
| `AUTHOR_ID` | `NUMBER(10)` | No | `PK_BOOK_AUTHOR`, `FK_BA_AUTHOR` | References `AUTHOR` |

### 4.6 `BOOK_COPY`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `COPY_ID` | `NUMBER(10)` | No | `PK_BOOK_COPY` | Surrogate physical copy key |
| `BOOK_ID` | `NUMBER(10)` | No | `FK_COPY_BOOK` | References `BOOK` |
| `ACCESSION_NO` | `VARCHAR2(40)` | No | `UQ_COPY_ACCESSION` | Unique barcode/accession ID |
| `LOCATION_CODE` | `VARCHAR2(50)` | Yes | — | Shelf/rack location code |
| `COPY_STATUS` | `VARCHAR2(15)` | No | `CK_COPY_STATUS` (`AVAILABLE`, `ISSUED`, `DAMAGED`, `LOST`, `WITHDRAWN`) | Current physical copy state |
| `ACQUIRED_DATE` | `DATE` | Yes | `DEFAULT SYSDATE` | Acquisition date |

### 4.7 `MEMBER`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `MEMBER_ID` | `NUMBER(10)` | No | `PK_MEMBER` | Surrogate member key |
| `MEMBER_NO` | `VARCHAR2(30)` | No | `UQ_MEMBER_NO` | Institutional ID (e.g., `24CT001`) |
| `FIRST_NAME` | `VARCHAR2(80)` | No | — | Given name (1NF) |
| `LAST_NAME` | `VARCHAR2(80)` | Yes | — | Family name (1NF) |
| `MEMBER_TYPE` | `VARCHAR2(20)` | No | `CK_MEMBER_TYPE` (`STUDENT`, `FACULTY`, `STAFF`) | Borrower category |
| `DEPARTMENT` | `VARCHAR2(100)` | Yes | — | Academic department |
| `EMAIL` | `VARCHAR2(120)` | Yes | `UQ_MEMBER_EMAIL` | Unique email address |
| `PHONE` | `VARCHAR2(20)` | Yes | — | Contact phone |
| `ADDRESS` | `VARCHAR2(250)` | Yes | — | Mailing address |
| `JOIN_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Registration date |
| `STATUS` | `VARCHAR2(15)` | No | `CK_MEMBER_STATUS` (`ACTIVE`, `SUSPENDED`, `INACTIVE`) | Borrowing eligibility status |

### 4.8 `APP_ROLE`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `ROLE_ID` | `NUMBER(10)` | No | `PK_APP_ROLE` | Surrogate role key |
| `ROLE_NAME` | `VARCHAR2(30)` | No | `UQ_APP_ROLE_NAME`, `CK_APP_ROLE_NAME` (`ADMIN`, `LIBRARIAN`, `MEMBER`) | Role identifier |
| `DESCRIPTION` | `VARCHAR2(200)` | Yes | — | Role responsibilities |

### 4.9 `USER_ACCOUNT`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `USER_ID` | `NUMBER(10)` | No | `PK_USER_ACCOUNT` | Surrogate user key |
| `USERNAME` | `VARCHAR2(50)` | No | `UQ_USERNAME` | Login username |
| `PASSWORD_HASH` | `VARCHAR2(250)` | No | — | Application-hashed credential |
| `ROLE_ID` | `NUMBER(10)` | No | `FK_USER_ROLE` | References `APP_ROLE` |
| `MEMBER_ID` | `NUMBER(10)` | Yes | `UQ_USER_MEMBER`, `FK_USER_MEMBER` | Optional 1:1 link to `MEMBER` |
| `ACCOUNT_STATUS` | `VARCHAR2(15)` | No | `CK_USER_STATUS` (`ACTIVE`, `DISABLED`, `LOCKED`) | Login state |
| `CREATED_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Creation timestamp |

### 4.10 `LIBRARY_POLICY`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `POLICY_ID` | `NUMBER(10)` | No | `PK_LIBRARY_POLICY` | Surrogate policy key |
| `POLICY_NAME` | `VARCHAR2(100)` | No | — | Policy label |
| `LOAN_DAYS` | `NUMBER(3)` | No | `CK_POLICY_LOAN_DAYS (> 0)` | Standard loan period |
| `MAX_ACTIVE_LOANS` | `NUMBER(3)` | No | `CK_POLICY_MAX_LOANS (> 0)` | Max concurrent loans per member |
| `FINE_PER_DAY` | `NUMBER(8,2)` | No | `CK_POLICY_FINE (>= 0)` | Daily overdue penalty rate |
| `MAX_RENEWALS` | `NUMBER(2)` | No | `CK_POLICY_RENEWALS (>= 0)` | Max renewals allowed per loan |
| `EFFECTIVE_FROM` | `DATE` | No | `DEFAULT SYSDATE` | Activation date |
| `ACTIVE_FLAG` | `CHAR(1)` | No | `CK_POLICY_ACTIVE` (`Y`, `N`) | Active indicator |

### 4.11 `BOOK_ISSUE`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `ISSUE_ID` | `NUMBER(10)` | No | `PK_BOOK_ISSUE` | Surrogate issue key |
| `MEMBER_ID` | `NUMBER(10)` | No | `FK_ISSUE_MEMBER` | Borrower (`MEMBER`) |
| `COPY_ID` | `NUMBER(10)` | No | `FK_ISSUE_COPY` | Borrowed copy (`BOOK_COPY`) |
| `ISSUE_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Checkout date |
| `DUE_DATE` | `DATE` | No | `CK_ISSUE_DATES (>= ISSUE_DATE)` | Loan return deadline |
| `ISSUED_BY` | `NUMBER(10)` | No | `FK_ISSUE_STAFF` | Staff user (`USER_ACCOUNT`) |
| `ISSUE_STATUS` | `VARCHAR2(15)` | No | `CK_ISSUE_STATUS` (`ISSUED`, `RETURNED`, `LOST`) | Loan state |
| `RENEWAL_COUNT` | `NUMBER(2)` | No | `CK_ISSUE_RENEWALS (>= 0)` | Number of renewals used |

### 4.12 `BOOK_RETURN`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `RETURN_ID` | `NUMBER(10)` | No | `PK_BOOK_RETURN` | Surrogate return key |
| `ISSUE_ID` | `NUMBER(10)` | No | `UQ_RETURN_ISSUE`, `FK_RETURN_ISSUE` | 1:0..1 link to `BOOK_ISSUE` |
| `RETURN_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Actual return date |
| `RECEIVED_BY` | `NUMBER(10)` | No | `FK_RETURN_STAFF` | Staff user (`USER_ACCOUNT`) |
| `COPY_CONDITION` | `VARCHAR2(15)` | No | `CK_RETURN_CONDITION` (`GOOD`, `DAMAGED`, `LOST`) | Inspection result |
| `REMARKS` | `VARCHAR2(500)` | Yes | — | Return notes |

### 4.13 `FINE`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `FINE_ID` | `NUMBER(10)` | No | `PK_FINE` | Surrogate fine key |
| `ISSUE_ID` | `NUMBER(10)` | No | `UQ_FINE_ISSUE`, `FK_FINE_ISSUE` | 1:0..1 link to `BOOK_ISSUE` |
| `ASSESSED_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Assessment date |
| `OVERDUE_DAYS` | `NUMBER(5)` | No | `CK_FINE_DAYS (>= 0)` | Days past due date |
| `AMOUNT` | `NUMBER(10,2)` | No | `CK_FINE_AMOUNT (>= 0)` | Total assessed fine |
| `FINE_STATUS` | `VARCHAR2(15)` | No | `CK_FINE_STATUS` (`UNPAID`, `PARTIAL`, `PAID`, `WAIVED`) | Settlement status |

### 4.14 `FINE_PAYMENT`
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `PAYMENT_ID` | `NUMBER(10)` | No | `PK_FINE_PAYMENT` | Surrogate payment key |
| `FINE_ID` | `NUMBER(10)` | No | `FK_PAYMENT_FINE` | References `FINE` |
| `PAYMENT_DATE` | `DATE` | No | `DEFAULT SYSDATE` | Payment timestamp |
| `AMOUNT` | `NUMBER(10,2)` | No | `CK_PAYMENT_AMOUNT (> 0)` | Installment amount |
| `PAYMENT_MODE` | `VARCHAR2(20)` | No | `CK_PAYMENT_MODE` (`CASH`, `CARD`, `UPI`, `BANK`, `OTHER`) | Payment channel |
| `REFERENCE_NO` | `VARCHAR2(80)` | Yes | — | Receipt or transaction ID |
| `RECEIVED_BY` | `NUMBER(10)` | No | `FK_PAYMENT_STAFF` | Staff user (`USER_ACCOUNT`) |

### 4.15 `MEMBER_AUDIT` *(Created in Week 14)*
| Column | Data Type | Nullable | Constraints | Description |
| :--- | :--- | :---: | :--- | :--- |
| `AUDIT_ID` | `NUMBER(10)` | No | `PK_MEMBER_AUDIT` | Populated by `SEQ_MEMBER_AUDIT` |
| `MEMBER_ID` | `NUMBER(10)` | Yes | — | Audited `MEMBER_ID` |
| `ACTION_TYPE` | `VARCHAR2(10)` | Yes | — | Operation (`UPDATE`) |
| `OLD_STATUS` | `VARCHAR2(15)` | Yes | — | Status prior to update |
| `NEW_STATUS` | `VARCHAR2(15)` | Yes | — | Status after update |
| `ACTION_DATE` | `DATE` | Yes | `DEFAULT SYSDATE` | Audit timestamp |
| `ACTION_USER` | `VARCHAR2(30)` | Yes | — | Oracle database `USER` |

---

## 5. PL/SQL Automation, Security & Indexing Architecture

- **Sequences & Key Triggers:** 14 Oracle `SEQUENCE` objects (`SEQ_CATEGORY`..`SEQ_PAYMENT`, `SEQ_MEMBER_AUDIT`) paired with 13 `BEFORE INSERT` row triggers eliminate race-prone `MAX(ID)+1` generation.
- **Business Validation & Auditing Triggers:**
  - `TRG_MEMBER_AUDIT` logs every `MEMBER.STATUS` change into `MEMBER_AUDIT`.
  - `TRG_BOOK_PRICE_CHECK` enforces positive book pricing (`> 0`).
  - `TRG_PAYMENT_VALIDATE` (`COMPOUND TRIGGER`) prevents overpayments without raising `ORA-04091`.
- **Modular Packages:**
  - `PKG_CIRCULATION` encapsulates `ISSUE_BOOK`, `RENEW_BOOK`, `RETURN_BOOK`, and `PAY_FINE` inside transactional `FOR UPDATE` blocks.
  - `PKG_REPORTS` provides formatted `DBMS_OUTPUT` reports (`SHOW_OVERDUE_BOOKS`, `SHOW_INVENTORY_SUMMARY`, `SHOW_MEMBER_LOANS`).
- **Views & Indexes:**
  - Views: `VW_AVAILABLE_BOOKS`, `VW_CURRENT_ISSUES`, `VW_FINE_BALANCE`.
  - Indexes: 9 search/FK indexes (`IDX_*`) plus `UQ_ACTIVE_COPY_ISSUE`, a function-based unique index on `BOOK_ISSUE (CASE WHEN ISSUE_STATUS = 'ISSUED' THEN COPY_ID END)` enforcing single active ownership per physical copy.
- **Least-Privilege Security:** Separate Oracle users (`LIB_ADMIN`, `LIB_STAFF`, `LIB_VIEWER`) in `XEPDB1` backed by `LIB_READ_ROLE` and `LIB_STAFF_ROLE`.

---

## 6. Testing Matrix, Requirements & Deployment Guide

### 6.1 Hardware & Software Requirements
- **RDBMS:** Oracle Database 21c Express Edition (`XEPDB1`) or Oracle 11g / 19c+
- **Client Tools:** Oracle SQL\*Plus, SQLcl, or Oracle SQL Developer
- **System Baseline:** Dual-core CPU (2 GHz+), 4 GB RAM (8 GB recommended), 20 GB disk, Windows 10/11 or Linux

### 6.2 Integrated Verification Suite (`Week 15`)
Running [`week_15_integration_testing_and_reports.sql`](../sql/week_15_integration_testing_and_reports.sql) confirms:
- **Zero invalid objects** in `USER_OBJECTS` and **zero disabled constraints** in `USER_CONSTRAINTS`.
- **Zero duplicate business keys** (`MEMBER_NO`, `ACCESSION_NO`, `ISBN`) and **zero double-issued copies**.
- **All 4 negative tests pass:** invalid price rejected (`ORA-20019`), fine overpayment rejected (`ORA-20020`), double-issue blocked (`ORA-20031`), suspended borrower blocked (`ORA-20030`).
- **Live cycle & audit verified:** `PKG_CIRCULATION.ISSUE_BOOK` → `RENEW_BOOK` → `RETURN_BOOK` and `TRG_MEMBER_AUDIT` logging verified cleanly.

---

## 7. 15-Week Implementation, Documentation & Output Index

| Week | Module / Topic | SQL Script | Documentation Guide | Output PDF |
| :---: | :--- | :--- | :--- | :--- |
| 01 | Requirement Analysis & SRS | [`week_01_requirement_analysis.sql`](../sql/week_01_requirement_analysis.sql) | [Week 01 Guide](week_01_requirement_analysis.md) | [Week 01 Output](../output/week_01_output.pdf) |
| 02 | Entities, Attributes & 3-Schema Architecture | [`week_02_entities_and_attributes.sql`](../sql/week_02_entities_and_attributes.sql) | [Week 02 Guide](week_02_entities_and_database_architecture.md) | [Week 02 Output](../output/week_02_output.pdf) |
| 03 | ER Model, Keys & 3NF Normalization | [`week_03_er_model_and_normalization.sql`](../sql/week_03_er_model_and_normalization.sql) | [Week 03 Guide](week_03_er_model_and_normalization.md) | [Week 03 Output](../output/week_03_output.pdf) |
| 04 | Oracle `XEPDB1` Setup, Tablespaces & Users | [`week_04_oracle_setup_and_security.sql`](../sql/week_04_oracle_setup_and_security.sql) | [Week 04 Guide](week_04_oracle_environment_and_setup.md) | [Week 04 Output](../output/week_04_output.pdf) |
| 05 | Core Tables & Constraints (DDL) | [`week_05_ddl_tables_and_constraints.sql`](../sql/week_05_ddl_tables_and_constraints.sql) | [Week 05 Guide](week_05_ddl_tables_and_constraints.md) | [Week 05 Output](../output/week_05_output.pdf) |
| 06 | Sample Data Population & DML Transactions | [`week_06_dml_sample_data.sql`](../sql/week_06_dml_sample_data.sql) | [Week 06 Guide](week_06_dml_and_sample_data.md) | [Week 06 Output](../output/week_06_output.pdf) |
| 07 | Basic Queries, Operators & SQL Functions | [`week_07_basic_queries_and_functions.sql`](../sql/week_07_basic_queries_and_functions.sql) | [Week 07 Guide](week_07_basic_queries_and_functions.md) | [Week 07 Output](../output/week_07_output.pdf) |
| 08 | Aggregate Functions, `GROUP BY` & Reports | [`week_08_aggregate_queries_and_reports.sql`](../sql/week_08_aggregate_queries_and_reports.sql) | [Week 08 Guide](week_08_aggregate_queries_and_reports.md) | [Week 08 Output](../output/week_08_output.pdf) |
| 09 | Joins, Set Operators & RBAC Security (DCL) | [`week_09_joins_set_operations_and_dcl.sql`](../sql/week_09_joins_set_operations_and_dcl.sql) | [Week 09 Guide](week_09_joins_set_operations_and_dcl.md) | [Week 09 Output](../output/week_09_output.pdf) |
| 10 | PL/SQL Fundamentals & Control Structures | [`week_10_plsql_fundamentals.sql`](../sql/week_10_plsql_fundamentals.sql) | [Week 10 Guide](week_10_plsql_fundamentals.md) | [Week 10 Output](../output/week_10_output.pdf) |
| 11 | Cursors (`REF CURSOR`, `FOR UPDATE`) & Exceptions | [`week_11_cursors_and_exceptions.sql`](../sql/week_11_cursors_and_exceptions.sql) | [Week 11 Guide](week_11_cursors_and_exceptions.md) | [Week 11 Output](../output/week_11_output.pdf) |
| 12 | ACID Transactions & Circulation Workflows | [`week_12_transactions_and_workflows.sql`](../sql/week_12_transactions_and_workflows.sql) | [Week 12 Guide](week_12_transactions_and_workflows.md) | [Week 12 Output](../output/week_12_output.pdf) |
| 13 | Stored Procedures, Functions & Collections | [`week_13_procedures_and_functions.sql`](../sql/week_13_procedures_and_functions.sql) | [Week 13 Guide](week_13_procedures_and_functions.md) | [Week 13 Output](../output/week_13_output.pdf) |
| 14 | Sequences, Triggers, Packages, Views & Indexes | [`week_14_sequences_triggers_and_packages.sql`](../sql/week_14_sequences_triggers_and_packages.sql) | [Week 14 Guide](week_14_packages_triggers_and_views.md) | [Week 14 Output](../output/week_14_output.pdf) |
| 15 | System Integration, Testing & Final Reports | [`week_15_integration_testing_and_reports.sql`](../sql/week_15_integration_testing_and_reports.sql) | [Week 15 Guide](week_15_integration_testing_and_deployment.md) | [Week 15 Output](../output/week_15_output.pdf) |

---

## 8. Conclusion, Future Enhancements & References

### Conclusion
The **Online Library Management System** demonstrates end-to-end relational engineering in Oracle SQL and PL/SQL—combining strict 3NF schema modeling, copy-level inventory fidelity, policy-driven circulation automation, compound-trigger financial controls, and least-privilege database administration into a unified, reproducible codebase.

### Future Enhancements
- REST API layer via **Oracle REST Data Services (ORDS)** or Python/Java backend connecting to `PKG_CIRCULATION`.
- Barcode / RFID accession scanning integrated directly with `BOOK_COPY.ACCESSION_NO`.
- Automated due-date reminder notifications via `DBMS_SCHEDULER`.
- Reservation hold queue entity (`BOOK_RESERVATION`) for titles with zero available copies.

### References
1. Elmasri, R. & Navathe, S. B., *Fundamentals of Database Systems*, Pearson.
2. Silberschatz, A., Korth, H. F. & Sudarshan, S., *Database System Concepts*, McGraw-Hill.
3. Oracle Corporation, *Oracle Database SQL Language Reference (21c)*.
4. Oracle Corporation, *Oracle Database PL/SQL Language Reference (21c)*.
5. Oracle Corporation, *Oracle Database Security Guide (21c)*.
