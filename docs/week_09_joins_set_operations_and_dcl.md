# Week 09 — Relational Joins, Set Operators & Database Security (DCL)

> **SQL Companion:** [`week_09_joins_set_operations_and_dcl.sql`](../sql/week_09_joins_set_operations_and_dcl.sql)  
> **Previous:** [Week 08 — Aggregate Queries & Reports](week_08_aggregate_queries_and_reports.md) | **Next:** [Week 10 — PL/SQL Fundamentals](week_10_plsql_fundamentals.md)

---

## 1. Learning Objectives

- Combine normalized tables using `INNER JOIN`, `LEFT/RIGHT/FULL OUTER JOIN`, `SELF JOIN`, `NATURAL JOIN`, and `CROSS JOIN`.
- Combine query result sets using Oracle set operators: `UNION`, `UNION ALL`, `INTERSECT`, and `MINUS`.
- Implement Role-Based Access Control (RBAC) in Oracle using `CREATE ROLE`, `GRANT`, and `REVOKE`.
- Inspect database objects and indexes through `USER_TABLES` and `USER_INDEXES`.

---

## 2. Join Types Applied to the Library Schema

| Join Type | Purpose | Project Demonstration |
| :--- | :--- | :--- |
| **`INNER JOIN`** | Only matching rows across tables | `BOOK` + `CATEGORY`, plus `BOOK_AUTHOR` + `AUTHOR` + `BOOK_COPY` |
| **`LEFT OUTER JOIN`** | All rows from left table + matching right rows | All `MEMBER`s including those with `0` loans |
| **`RIGHT OUTER JOIN`** | All rows from right table + matching left rows | All `USER_ACCOUNT`s including system `admin_demo` (`MEMBER_ID IS NULL`) |
| **`FULL OUTER JOIN`** | All rows from both tables | Full audit of `MEMBER` vs `USER_ACCOUNT` coverage |
| **`SELF JOIN`** | Table joined to itself | Pairs of different `BOOK` titles sharing the same `CATEGORY_ID` |
| **`NATURAL JOIN`** | Auto-joins same-named columns *(use cautiously)* | `CATEGORY NATURAL JOIN BOOK` on `CATEGORY_ID` |
| **`CROSS JOIN`** | Cartesian product ($M \times N$) | Every `CATEGORY` paired with every `APP_ROLE` |

---

## 3. Set Operators

All `SELECT` queries combined with set operators must share the **same number of columns** and **compatible data types**:

- **`UNION`:** Distinct union of results (sorts and removes duplicates).
- **`UNION ALL`:** Fast concatenation retaining all duplicates.
- **`INTERSECT`:** Rows common to both queries (e.g., members who have both borrowed and returned books).
- **`MINUS`:** Rows in the first query absent from the second (e.g., `ACTIVE` members who have never borrowed any book).

---

## 4. Oracle Database Security (DCL & RBAC)

Instead of granting table privileges individually to every employee, privileges are bundled into **database roles** (`LIB_READ_ROLE` and `LIB_STAFF_ROLE`) in [`week_09_joins_set_operations_and_dcl.sql`](../sql/week_09_joins_set_operations_and_dcl.sql):

- `LIB_READ_ROLE` → `SELECT` on catalog tables (`CATEGORY`, `PUBLISHER`, `AUTHOR`, `BOOK`, `BOOK_COPY`) → assigned to `LIB_VIEWER`.
- `LIB_STAFF_ROLE` → inherits `LIB_READ_ROLE` + circulation DML (`MEMBER`, `BOOK_ISSUE`, `BOOK_RETURN`, `FINE`, `FINE_PAYMENT`) → assigned to `LIB_STAFF`.

---

**Previous:** [Week 08 — Aggregate Queries & Reports](week_08_aggregate_queries_and_reports.md) | **Next:** [Week 10 — PL/SQL Fundamentals](week_10_plsql_fundamentals.md)
