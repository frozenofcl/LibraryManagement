# Week 05 — Core Tables, Keys & Integrity Constraints (DDL)

> **SQL Companion:** [`week_05_ddl_tables_and_constraints.sql`](../sql/week_05_ddl_tables_and_constraints.sql)  
> **Previous:** [Week 04 — Oracle Environment Setup](week_04_oracle_environment_and_setup.md) | **Next:** [Week 06 — Sample Data & DML](week_06_dml_and_sample_data.md)

---

## 1. Learning Objectives

- Implement a 3NF relational schema in Oracle using Data Definition Language (`CREATE TABLE`, `ALTER TABLE`, `RENAME`, `TRUNCATE`, `DROP`).
- Choose proper Oracle data types (`NUMBER(p)`, `NUMBER(p,s)`, `VARCHAR2(n)`, `CHAR(1)`, `DATE`).
- Enforce domain, entity, and referential integrity with explicitly named constraints (`PK_`, `FK_`, `UQ_`, `CK_`).
- Order `CREATE TABLE` statements parent-first and `DROP TABLE` statements child-first.

---

## 2. DDL Commands Summary & Auto-Commit Behavior

| DDL Command | Action | Rollback Possible? |
| :--- | :--- | :---: |
| `CREATE TABLE` | Creates table columns, defaults, and constraints | No (auto-committed) |
| `ALTER TABLE` | Adds/modifies columns or adds/drops constraints | No (auto-committed) |
| `RENAME` | Renames an existing table or object | No (auto-committed) |
| `TRUNCATE TABLE` | Instantly removes all rows while keeping table structure | No (auto-committed) |
| `DROP TABLE` | Permanently removes structure, indexes, and rows | No (auto-committed) |

---

## 3. Parent-First Table Creation Order

Oracle rejects a `FOREIGN KEY` referencing a table that does not yet exist. [`week_05_ddl_tables_and_constraints.sql`](../sql/week_05_ddl_tables_and_constraints.sql) creates all **14 core tables** in strict dependency order:

1. **Independent Lookup & Master Tables:** `CATEGORY`, `PUBLISHER`, `AUTHOR`, `MEMBER`, `APP_ROLE`, `LIBRARY_POLICY`
2. **Catalog & Copy Inventory:** `BOOK` → `BOOK_AUTHOR` → `BOOK_COPY`
3. **Authentication Accounts:** `USER_ACCOUNT` *(depends on `APP_ROLE`, optional `MEMBER`)*
4. **Circulation & Fines:** `BOOK_ISSUE` → `BOOK_RETURN` → `FINE` → `FINE_PAYMENT`

---

## 4. Constraint Naming Convention

Explicit constraint names make debugging (`ORA-00001`, `ORA-02291`, `ORA-02290`) and `ALTER TABLE` maintenance straightforward:

| Prefix | Constraint Type | Example from Schema |
| :--- | :--- | :--- |
| `PK_` | Primary Key | `PK_BOOK_AUTHOR` (`BOOK_ID, AUTHOR_ID`) |
| `UQ_` | Unique Constraint | `UQ_COPY_ACCESSION`, `UQ_RETURN_ISSUE`, `UQ_USER_MEMBER` |
| `FK_` | Foreign Key | `FK_ISSUE_COPY` → `BOOK_COPY(COPY_ID)` |
| `CK_` | Check Constraint | `CK_ISSUE_DATES` (`DUE_DATE >= ISSUE_DATE`), `CK_BOOK_PRICE` (`PRICE >= 0`) |

---

## 5. Verification via Oracle Data Dictionary

After running [`week_05_ddl_tables_and_constraints.sql`](../sql/week_05_ddl_tables_and_constraints.sql), verify all 14 tables and their constraints:

```sql
SELECT TABLE_NAME FROM USER_TABLES ORDER BY TABLE_NAME;
SELECT TABLE_NAME, CONSTRAINT_TYPE, COUNT(*)
FROM USER_CONSTRAINTS
GROUP BY TABLE_NAME, CONSTRAINT_TYPE
ORDER BY TABLE_NAME;
```

---

**Previous:** [Week 04 — Oracle Environment Setup](week_04_oracle_environment_and_setup.md) | **Next:** [Week 06 — Sample Data & DML](week_06_dml_and_sample_data.md)
