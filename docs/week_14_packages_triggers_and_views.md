# Week 14 — Sequences, Triggers, Packages, Views & Indexes

> **SQL Companion:** [`week_14_sequences_triggers_and_packages.sql`](../sql/week_14_sequences_triggers_and_packages.sql)  
> **Previous:** [Week 13 — Stored Procedures, Functions & Collections](week_13_procedures_and_functions.md) | **Next:** [Week 15 — System Integration & Testing](week_15_integration_testing_and_deployment.md)

---

## 1. Learning Objectives

- Replace manual `MAX(ID)+1` numbering with concurrent-safe Oracle **Sequences** and **`BEFORE INSERT` triggers**.
- Enforce automated data validation, auditing (`MEMBER_AUDIT`), and overpayment guards using **Row Triggers** and **Compound Triggers**.
- Group modular APIs into **PL/SQL Packages** (`PKG_CIRCULATION` & `PKG_REPORTS`).
- Optimize query performance and enforce active-loan uniqueness with **Indexes** and **Reporting Views**.

---

## 2. Automation Architecture Created in Week 14

### Sequences & Auto-Key Triggers (14 Sequences + 13 `BI` Triggers)
Every core entity receives its own sequence starting at `100` (`SEQ_CATEGORY` through `SEQ_PAYMENT`) paired with a `BEFORE INSERT` trigger (`TRG_*_BI`) that auto-populates the primary key whenever `NULL` is supplied, plus `SEQ_MEMBER_AUDIT` (starting at `1`).

### Audit & Validation Triggers
- **`TRG_MEMBER_AUDIT` (`AFTER UPDATE OF STATUS ON MEMBER`):** Records every status transition (`OLD_STATUS → NEW_STATUS`), timestamp, and database `USER` into `MEMBER_AUDIT`.
- **`TRG_BOOK_PRICE_CHECK` (`BEFORE INSERT OR UPDATE OF PRICE ON BOOK`):** Rejects non-positive prices (`<= 0`) with `ORA-20019`.
- **`TRG_PAYMENT_VALIDATE` (`FOR INSERT ON FINE_PAYMENT COMPOUND TRIGGER`):** Collects touched `FINE_ID`s row-by-row and checks cumulative payments in `AFTER STATEMENT` — rejecting overpayments (`ORA-20020`) while cleanly avoiding Oracle's `ORA-04091` mutating-table error even on multi-row inserts.

---

## 3. PL/SQL Packages

| Package | Public Procedures | Responsibility |
| :--- | :--- | :--- |
| **`PKG_CIRCULATION`** | `ISSUE_BOOK`, `RENEW_BOOK`, `RETURN_BOOK`, `PAY_FINE` | Complete circulation lifecycle governed by `LIBRARY_POLICY` (`MAX_RENEWALS`, `LOAN_DAYS`, `MAX_ACTIVE_LOANS`, `FINE_PER_DAY`) |
| **`PKG_REPORTS`** | `SHOW_OVERDUE_BOOKS`, `SHOW_INVENTORY_SUMMARY`, `SHOW_MEMBER_LOANS` | Formatted console diagnostics via `DBMS_OUTPUT` |

---

## 4. Views & Indexes (External & Physical Schemas)

### Reporting Views
- **`VW_AVAILABLE_BOOKS`** — Catalog titles with live count of `'AVAILABLE'` physical copies.
- **`VW_CURRENT_ISSUES`** — Active loans joined with borrower, book title, accession no., and derived `OVERDUE_DAYS`.
- **`VW_FINE_BALANCE`** — Live fine ledger showing assessed, paid, and outstanding balance per fine.

### Indexes (10 Total)
- 9 B-Tree search & foreign-key indexes (`IDX_BOOK_TITLE`, `IDX_BOOK_CATEGORY`, `IDX_COPY_BOOK`, `IDX_COPY_STATUS`, `IDX_ISSUE_MEMBER`, `IDX_ISSUE_COPY_STATUS`, `IDX_ISSUE_DUE_DATE`, `IDX_FINE_STATUS`, `IDX_PAYMENT_FINE`).
- 1 **Function-Based Unique Index** (`UQ_ACTIVE_COPY_ISSUE` on `CASE WHEN ISSUE_STATUS = 'ISSUED' THEN COPY_ID END`): guarantees at the storage-engine level that a copy can never hold two concurrent active loans while permitting unlimited `'RETURNED'` history.

---

**Previous:** [Week 13 — Stored Procedures, Functions & Collections](week_13_procedures_and_functions.md) | **Next:** [Week 15 — System Integration & Testing](week_15_integration_testing_and_deployment.md)
