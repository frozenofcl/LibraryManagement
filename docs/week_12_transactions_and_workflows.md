# Week 12: Transactions & Circulation Workflows

SQL: [week_12_transactions_and_workflows.sql](../sql/week_12_transactions_and_workflows.sql) | Output: [PDF](../output/week_12_output.pdf)

## Transaction Basics

Starts with `SAVEPOINT`, partial `ROLLBACK TO`, and `COMMIT` practice on `MEMBER`, followed by two consistency queries checking that no copy has more than one active `ISSUED` row and `BOOK_COPY.COPY_STATUS` matches `BOOK_ISSUE`.

## Book Issue Block

Locks the member (`FOR UPDATE`) to confirm `STATUS = 'ACTIVE'`, locks the copy (`FOR UPDATE`) to confirm `COPY_STATUS = 'AVAILABLE'`, checks open loan count against `LIBRARY_POLICY.MAX_ACTIVE_LOANS`, inserts into `BOOK_ISSUE` with `DUE_DATE = TRUNC(SYSDATE) + LOAN_DAYS`, sets `COPY_STATUS = 'ISSUED'`, and commits (or rolls back on error).

## Book Return Block

Locks the active `BOOK_ISSUE` row, computes overdue days (`GREATEST(TRUNC(SYSDATE) - TRUNC(DUE_DATE), 0)`), inserts into `BOOK_RETURN`, marks the issue `RETURNED`, sets the copy back to `AVAILABLE`, and inserts into `FINE` if `OVERDUE_DAYS * FINE_PER_DAY > 0`.

Prev: [Week 11](week_11_cursors_and_exceptions.md) | Next: [Week 13](week_13_procedures_and_functions.md)
