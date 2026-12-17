# Week 13 — Stored Procedures, Functions, Records & Collections

> **SQL Companion:** [`week_13_procedures_and_functions.sql`](../sql/week_13_procedures_and_functions.sql)  
> **Previous:** [Week 12 — Transactions & Circulation Workflows](week_12_transactions_and_workflows.md) | **Next:** [Week 14 — Sequences, Triggers, Packages & Views](week_14_packages_triggers_and_views.md)

---

## 1. Learning Objectives

- Encapsulate reusable database logic in stored **Procedures** (`IN`, `OUT`, `IN OUT`) and **Functions** (`RETURN`).
- Invoke stored functions directly inside SQL `SELECT` statements (`DUAL` or table queries).
- Implement full library service procedures: member registration, copy accessioning, book issue, book return, and fine payment recording.
- Process structured multi-column data in memory using PL/SQL `RECORD` types and associative arrays (`INDEX BY PLS_INTEGER`).

---

## 2. Procedures vs Functions

| Feature | Stored Procedure | Stored Function |
| :--- | :--- | :--- |
| **Primary Purpose** | Performs business actions / DML transactions | Computes and returns a scalar or typed value |
| **Return Mechanism** | Zero or more `OUT` / `IN OUT` parameters | Mandatory single `RETURN` clause |
| **Callable in `SELECT`?** | No | Yes (when free of side-effect DML) |
| **Execution Syntax** | `EXEC PRC_DISPLAY_BOOK(1);` or PL/SQL block | `SELECT FN_CALCULATE_FINE(...) FROM DUAL;` |

---

## 3. Stored Subprograms Implemented

### Functions
- **`FN_CALCULATE_FINE(P_DUE_DATE, P_RETURN_DATE)`** — Dynamically reads the active `LIBRARY_POLICY.FINE_PER_DAY` rate and returns `GREATEST(RETURN - DUE, 0) * FINE_PER_DAY`.
- **`FN_FINE_BALANCE(P_FINE_ID)`** — Computes `FINE.AMOUNT - SUM(FINE_PAYMENT.AMOUNT)`.
- **`FN_BOOK_STOCK_VALUE(P_BOOK_ID)`** — Multiplies `BOOK.PRICE` by active physical copies in `BOOK_COPY` (excluding `'LOST'` and `'WITHDRAWN'`).

### Procedures
- **`PRC_DISPLAY_BOOK(P_BOOK_ID)`** — Displays title, price, and count of `'AVAILABLE'` copies.
- **`PRC_GET_BOOK_STOCK(P_BOOK_ID, P_AVAILABLE OUT)`** — Demonstrates `OUT` parameter binding.
- **`PRC_APPLY_DISCOUNT(P_PRICE IN OUT, P_DISCOUNT_PCT)`** — Demonstrates `IN OUT` parameter mutation.
- **`PRC_REGISTER_MEMBER(...)`** & **`PRC_ADD_BOOK_COPY(...)`** — Handles registration with `DUP_VAL_ON_INDEX` error reporting.
- **`PRC_ISSUE_BOOK`**, **`PRC_RETURN_BOOK`**, **`PRC_RECORD_FINE_PAYMENT`** — Transactional circulation & payment subprograms. *(Superseded in Week 14 by sequence-backed triggers inside `PKG_CIRCULATION` to eliminate `MAX(ID)+1` concurrency risks.)*

---

**Previous:** [Week 12 — Transactions & Circulation Workflows](week_12_transactions_and_workflows.md) | **Next:** [Week 14 — Sequences, Triggers, Packages & Views](week_14_packages_triggers_and_views.md)
