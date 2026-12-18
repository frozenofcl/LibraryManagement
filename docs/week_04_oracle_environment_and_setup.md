# Week 04: Oracle Environment Setup

SQL: [week_04_oracle_setup_and_security.sql](../sql/week_04_oracle_setup_and_security.sql) | Output: [PDF](../output/week_04_output.pdf)

## Pluggable Database (`XEPDB1`)

In Oracle 21c XE, local application users (without the `C##` prefix) must be created inside `XEPDB1`, not `CDB$ROOT` (otherwise Oracle raises `ORA-65096`):

```sql
ALTER SESSION SET CONTAINER = XEPDB1;
SHOW CON_NAME;
```

## Tablespace

Create `LIBRARY_TS` in the same directory shown by `SELECT FILE_NAME FROM DBA_DATA_FILES;`:

```sql
CREATE TABLESPACE LIBRARY_TS
    DATAFILE 'C:\app\Frozen\product\21c\oradata\XE\XEPDB1\library_ts01.dbf'
    SIZE 50M
    AUTOEXTEND ON NEXT 10M MAXSIZE 500M;
```

## Users

| User | Role | Privileges |
| :--- | :--- | :--- |
| `LIB_ADMIN` | Schema owner | `CREATE SESSION`, `CREATE TABLE`, `CREATE VIEW`, `CREATE SEQUENCE`, `CREATE PROCEDURE`, `CREATE TRIGGER`, `CREATE ROLE`, unlimited quota on `LIBRARY_TS` |
| `LIB_STAFF` | Desk staff | `CREATE SESSION` (table privileges granted in Week 09) |
| `LIB_VIEWER` | Read-only user | `CREATE SESSION` (read privileges granted in Week 09) |

## Useful Session Commands

- `CONNECT LIB_ADMIN/<pwd>@localhost:1521/XEPDB1`
- `SHOW USER;` / `SHOW CON_NAME;`
- `SET SERVEROUTPUT ON;`
- `SET LINESIZE 180; SET PAGESIZE 100;`

Prev: [Week 03](week_03_er_model_and_normalization.md) | Next: [Week 05](week_05_ddl_tables_and_constraints.md)
