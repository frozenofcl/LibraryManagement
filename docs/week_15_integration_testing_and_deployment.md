# Week 15 — System Integration, Validation Suite & Viva Preparation

> **SQL Companion:** [`week_15_integration_testing_and_reports.sql`](../sql/week_15_integration_testing_and_reports.sql)  
> **Master Runner:** [`run_all.sql`](../sql/run_all.sql)  
> **Previous:** [Week 14 — Sequences, Triggers, Packages & Views](week_14_packages_triggers_and_views.md) | **Full Report:** [Complete Project Documentation](COMPLETE_PROJECT_DOCUMENTATION.md)

---

## 1. Learning Objectives

- Verify compilation status of every table, constraint, index, view, trigger, function, procedure, and package via Oracle data dictionary views.
- Execute structural & referential integrity audits across all 15 tables.
- Validate security guards and triggers with automated negative-test blocks.
- Run a complete end-to-end live circulation & audit cycle (`ISSUE_BOOK` → `RENEW_BOOK` → `RETURN_BOOK` → `MEMBER_AUDIT`).

---

## 2. Verification & Test Matrix

[`week_15_integration_testing_and_reports.sql`](../sql/week_15_integration_testing_and_reports.sql) executes and validates the following test suite:

| # | Test Case | Mechanism Verified | Expected Outcome |
| :---: | :--- | :--- | :--- |
| 1 | Invalid object check | `USER_OBJECTS WHERE STATUS <> 'VALID'` | 0 rows returned |
| 2 | Disabled constraint check | `USER_CONSTRAINTS WHERE STATUS <> 'ENABLED'` | 0 rows returned |
| 3 | Natural key uniqueness | `MEMBER_NO`, `ACCESSION_NO`, `ISBN` duplicate checks | 0 duplicate rows |
| 4 | Active-loan copy uniqueness | `BOOK_ISSUE` active count `> 1` | 0 rows returned |
| 5 | Zero/negative book price | `TRG_BOOK_PRICE_CHECK` | Rejected (`ORA-20019` — `[PASS]`) |
| 6 | Excessive fine payment | `TRG_PAYMENT_VALIDATE` compound trigger | Rejected (`ORA-20020` — `[PASS]`) |
| 7 | Double-issue same copy | `PKG_CIRCULATION.ISSUE_BOOK` + `UQ_ACTIVE_COPY_ISSUE` | Rejected (`ORA-20031` — `[PASS]`) |
| 8 | Suspended member borrowing | `PKG_CIRCULATION.ISSUE_BOOK` | Rejected (`ORA-20030` — `[PASS]`) |
| 9 | Full issue → renew → return cycle | `PKG_CIRCULATION` + `SEQ_*` + `LIBRARY_POLICY` | Committed & copy restored `'AVAILABLE'` |
| 10 | Member status audit trail | `TRG_MEMBER_AUDIT` | Logged `ACTIVE → SUSPENDED → ACTIVE` in `MEMBER_AUDIT` |

---

## 3. Common Viva & Exam Questions

1. **Why separate `BOOK` and `BOOK_COPY` instead of keeping `TOTAL_COPIES` on `BOOK`?**
   Tracking each physical copy (`ACCESSION_NO`, `LOCATION_CODE`, `COPY_STATUS`) enables condition monitoring (`GOOD`, `DAMAGED`, `LOST`) and exact loan tracing per barcode/accession number.
2. **How does `UQ_ACTIVE_COPY_ISSUE` allow multiple historical issues for one copy while blocking two active issues?**
   Oracle B-tree indexes do not store all-`NULL` keys. Returning `COPY_ID` only when `ISSUE_STATUS = 'ISSUED'` and `NULL` otherwise enforces uniqueness strictly on active loans.
3. **Why use a `COMPOUND TRIGGER` for `TRG_PAYMENT_VALIDATE`?**
   Querying `FINE_PAYMENT` inside a regular row-level trigger causes `ORA-04091` (mutating table) during multi-row inserts. A compound trigger aggregates touched `FINE_ID`s in `AFTER EACH ROW` and validates totals safely in `AFTER STATEMENT`.
4. **Difference between `DELETE`, `TRUNCATE`, and `DROP`?**
   `DELETE` is rollback-able DML; `TRUNCATE` is auto-committed DDL removing all rows; `DROP` is auto-committed DDL removing the entire table structure.
5. **What is the difference between Logical and Physical Data Independence?**
   Logical protects external views/queries when conceptual tables change; physical protects conceptual tables when storage files or indexes change.

---

**Previous:** [Week 14 — Sequences, Triggers, Packages & Views](week_14_packages_triggers_and_views.md) | **Full Report:** [Complete Project Documentation](COMPLETE_PROJECT_DOCUMENTATION.md)
