# Week 04 — Oracle Environment Setup, Tablespaces & User Provisioning

> **SQL Companion:** [`week_04_oracle_setup_and_security.sql`](../sql/week_04_oracle_setup_and_security.sql)  
> **Previous:** [Week 03 — ER Model & Normalization](week_03_er_model_and_normalization.md) | **Next:** [Week 05 — Core Tables & DDL Constraints](week_05_ddl_tables_and_constraints.md)

---

## 1. Learning Objectives

- Understand Oracle Multitenant Architecture (`CDB$ROOT` vs Pluggable Database `XEPDB1`).
- Provision permanent and temporary **Tablespaces** (`LIBRARY_TS`) with `AUTOEXTEND`.
- Create dedicated application schemas (`LIB_ADMIN`) and operational accounts (`LIB_STAFF`, `LIB_VIEWER`).
- Inspect Oracle version, container context, and dictionary objects safely using SQL\*Plus / SQLcl.

---

## 2. Container Architecture (`CDB$ROOT` vs `XEPDB1`)

In **Oracle Database 21c XE**, creating local application users (without the `C##` common-user prefix) **must** happen inside the pluggable database (`XEPDB1`), never inside `CDB$ROOT`. Attempting to create `LIB_ADMIN` in `CDB$ROOT` raises `ORA-65096`.

```sql
ALTER SESSION SET CONTAINER = XEPDB1;
SHOW CON_NAME;   -- Expected: XEPDB1
```

---

## 3. Tablespaces & Storage Allocation

A **tablespace** is a logical storage container backed by physical `.dbf` datafiles:

```sql
CREATE TABLESPACE LIBRARY_TS
    DATAFILE 'C:\app\Frozen\oradata\XE\XEPDB1\library_ts01.dbf'
    SIZE 50M
    AUTOEXTEND ON NEXT 10M MAXSIZE 500M;
```

> **Tip:** Always check existing datafile directories via `SELECT FILE_NAME FROM DBA_DATA_FILES;` before creating a new tablespace.

---

## 4. Application Schema Accounts

Following the **Principle of Least Privilege**, never create project tables inside `SYS` or `SYSTEM`. Provision a dedicated schema owner and operational accounts:

| Oracle Account | Purpose | Granted System Privileges |
| :--- | :--- | :--- |
| `LIB_ADMIN` | Owns all 15 library tables, packages, triggers & views | `CREATE SESSION`, `CREATE TABLE`, `CREATE VIEW`, `CREATE SEQUENCE`, `CREATE PROCEDURE`, `CREATE TRIGGER`, `CREATE ROLE`, unlimited quota on `LIBRARY_TS` |
| `LIB_STAFF` | Circulation desk staff connecting via roles | `CREATE SESSION` (object privileges granted via `LIB_STAFF_ROLE` in Week 09) |
| `LIB_VIEWER` | Read-only catalog / reporting account | `CREATE SESSION` (read privileges granted via `LIB_READ_ROLE` in Week 09) |

---

## 5. Essential SQL\*Plus / SQLcl Session Commands

| Command | Purpose |
| :--- | :--- |
| `CONNECT LIB_ADMIN/<pwd>@localhost:1521/XEPDB1` | Connect directly to the pluggable database schema |
| `SHOW USER;` | Verify current schema user |
| `SHOW CON_NAME;` | Confirm connected PDB (`XEPDB1`) |
| `SET SERVEROUTPUT ON;` | Enable `DBMS_OUTPUT.PUT_LINE` output in PL/SQL |
| `SET LINESIZE 180; SET PAGESIZE 100;` | Format wide query results cleanly |

---

**Previous:** [Week 03 — ER Model & Normalization](week_03_er_model_and_normalization.md) | **Next:** [Week 05 — Core Tables & DDL Constraints](week_05_ddl_tables_and_constraints.md)
