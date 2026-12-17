# Week 11 — PL/SQL Cursors & Exception Handling

> **SQL Companion:** [`week_11_cursors_and_exceptions.sql`](../sql/week_11_cursors_and_exceptions.sql)  
> **Previous:** [Week 10 — PL/SQL Fundamentals](week_10_plsql_fundamentals.md) | **Next:** [Week 12 — Transactions & Circulation Workflows](week_12_transactions_and_workflows.md)

---

## 1. Learning Objectives

- Inspect implicit cursor attributes (`SQL%FOUND`, `SQL%NOTFOUND`, `SQL%ROWCOUNT`).
- Process multi-row result sets row-by-row using explicit cursors (`OPEN`, `FETCH`, `CLOSE`) and cursor `FOR` loops.
- Filter reusable queries with parameterized cursors and dynamic cursor variables (`SYS_REFCURSOR`).
- Lock active rows safely with `SELECT ... FOR UPDATE` and `WHERE CURRENT OF`.
- Handle Oracle predefined exceptions and custom user-defined business-rule exceptions.

---

## 2. Cursor Types Compared

| Cursor Type | Lifecycle Management | Primary Use Case |
| :--- | :--- | :--- |
| **Implicit Cursor** | Automatic by Oracle | `INSERT`, `UPDATE`, `DELETE`, single-row `SELECT INTO` |
| **Explicit Cursor** | Manual (`DECLARE`, `OPEN`, `FETCH`, `CLOSE`) | Fine-grained multi-row loop control & `%ROWCOUNT` tracking |
| **Cursor `FOR` Loop** | Automatic `OPEN`/`FETCH`/`CLOSE` | Clean, concise multi-row iteration without boilerplate |
| **Parameterized Cursor** | Accepts arguments on open | Reusable queries (`C_MEMBER_LOANS(P_MEMBER_ID)`) |
| **`SYS_REFCURSOR`** | Weak dynamic cursor variable | Returning result sets or binding queries at runtime |

> **Concurrency Rule:** Always issue `COMMIT` or `ROLLBACK` **after** a `FOR UPDATE` cursor loop finishes — committing inside a `FOR UPDATE` loop releases locks and triggers `ORA-01002: fetch out of sequence`.

---

## 3. Exception Handling Reference

| Oracle Exception | Error Code | Triggering Condition |
| :--- | :---: | :--- |
| `NO_DATA_FOUND` | `ORA-01403` | `SELECT INTO` returns zero rows |
| `TOO_MANY_ROWS` | `ORA-01422` | `SELECT INTO` returns more than one row |
| `DUP_VAL_ON_INDEX` | `ORA-00001` | Duplicate Primary Key or `UNIQUE` key inserted |
| `ZERO_DIVIDE` | `ORA-01476` | Division by zero |
| `WHEN OTHERS` | Any | Catch-all handler inspecting `SQLCODE` and `SQLERRM` |
| **User-Defined (`E_MEMBER_NOT_ACTIVE`)** | Custom | Raised explicitly via `RAISE` when `MEMBER.STATUS <> 'ACTIVE'` |

---

**Previous:** [Week 10 — PL/SQL Fundamentals](week_10_plsql_fundamentals.md) | **Next:** [Week 12 — Transactions & Circulation Workflows](week_12_transactions_and_workflows.md)
