# Week 12 — Transaction Control & Atomic Circulation Workflows

> **SQL Companion:** [`week_12_transactions_and_workflows.sql`](../sql/week_12_transactions_and_workflows.sql)  
> **Previous:** [Week 11 — Cursors & Exception Handling](week_11_cursors_and_exceptions.md) | **Next:** [Week 13 — Stored Procedures, Functions & Collections](week_13_procedures_and_functions.md)

---

## 1. Learning Objectives

- Guarantee **ACID** consistency during multi-table circulation operations using `COMMIT`, `ROLLBACK`, and `SAVEPOINT`.
- Prevent race conditions (two librarians issuing the same copy simultaneously) with pessimistic row locking (`SELECT ... FOR UPDATE`).
- Validate transaction invariants across `BOOK_COPY` and `BOOK_ISSUE`.
- Implement end-to-end atomic **Book Issue** and **Book Return** PL/SQL transaction blocks driven by `LIBRARY_POLICY`.

---

## 2. Atomic Issue Workflow Steps

When issuing a copy (`COPY_ID`) to a member (`MEMBER_ID`), all checks and updates run inside a single atomic transaction:

1. **Lock & Validate Member:** `SELECT STATUS ... FROM MEMBER WHERE MEMBER_ID = ... FOR UPDATE` → verify `STATUS = 'ACTIVE'`.
2. **Lock & Validate Physical Copy:** `SELECT COPY_STATUS ... FROM BOOK_COPY WHERE COPY_ID = ... FOR UPDATE` → verify `COPY_STATUS = 'AVAILABLE'`.
3. **Verify Policy Quota:** Count active `'ISSUED'` rows for the member and compare against `LIBRARY_POLICY.MAX_ACTIVE_LOANS`.
4. **Insert Loan & Update Inventory:** Insert into `BOOK_ISSUE` (`DUE_DATE = TRUNC(SYSDATE) + LOAN_DAYS`) and set `BOOK_COPY.COPY_STATUS = 'ISSUED'`.
5. **Commit or Rollback:** `COMMIT` only if every step succeeds; `ROLLBACK` on any exception.

---

## 3. Atomic Return & Fine Assessment Workflow

1. **Lock Active Issue:** Query `BOOK_ISSUE WHERE COPY_ID = ... AND ISSUE_STATUS = 'ISSUED' FOR UPDATE`.
2. **Compute Overdue Days:** `GREATEST(TRUNC(SYSDATE) - TRUNC(DUE_DATE), 0)`.
3. **Record Return:** Insert into `BOOK_RETURN`, update `BOOK_ISSUE.ISSUE_STATUS = 'RETURNED'`, and restore `BOOK_COPY.COPY_STATUS = 'AVAILABLE'`.
4. **Assess Fine:** If `OVERDUE_DAYS * FINE_PER_DAY > 0`, insert a corresponding row into `FINE` with status `'UNPAID'`.

---

## 4. Consistency Audit Queries

[`week_12_transactions_and_workflows.sql`](../sql/week_12_transactions_and_workflows.sql) runs two invariant checks (both must return **0 rows**):
- No `COPY_ID` has more than one row in `BOOK_ISSUE` with `ISSUE_STATUS = 'ISSUED'`.
- `BOOK_COPY.COPY_STATUS = 'ISSUED'` if and only if an active loan exists in `BOOK_ISSUE`.

---

**Previous:** [Week 11 — Cursors & Exception Handling](week_11_cursors_and_exceptions.md) | **Next:** [Week 13 — Stored Procedures, Functions & Collections](week_13_procedures_and_functions.md)
