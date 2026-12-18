# Week 14: Sequences, Triggers, Packages & Views

SQL: [week_14_sequences_triggers_and_packages.sql](../sql/week_14_sequences_triggers_and_packages.sql) | Output: [PDF](../output/week_14_output.pdf)

## Sequences & Triggers

- 14 sequences (`SEQ_CATEGORY`..`SEQ_PAYMENT` starting at `100`, plus `SEQ_MEMBER_AUDIT` at `1`) and 13 `BEFORE INSERT` triggers (`TRG_*_BI`) that auto-fill null primary keys.
- `TRG_MEMBER_AUDIT`: creates `MEMBER_AUDIT` and logs `OLD_STATUS` -> `NEW_STATUS` changes on `MEMBER.STATUS`.
- `TRG_BOOK_PRICE_CHECK`: rejects prices `<= 0` (`ORA-20019`).
- `TRG_PAYMENT_VALIDATE`: compound trigger on `FINE_PAYMENT` that tracks inserted `FINE_ID`s in `AFTER EACH ROW` and checks total payments in `AFTER STATEMENT` (`ORA-20020`), avoiding `ORA-04091` mutating-table errors.

## Packages

- `PKG_CIRCULATION`: `ISSUE_BOOK`, `RENEW_BOOK`, `RETURN_BOOK`, `PAY_FINE` (uses `LIBRARY_POLICY` and `FOR UPDATE` locking).
- `PKG_REPORTS`: `SHOW_OVERDUE_BOOKS`, `SHOW_INVENTORY_SUMMARY`, `SHOW_MEMBER_LOANS`.

## Views & Indexes

- Views: `VW_AVAILABLE_BOOKS`, `VW_CURRENT_ISSUES`, `VW_FINE_BALANCE`.
- Indexes: 9 B-tree indexes (`IDX_*`) plus function-based unique index `UQ_ACTIVE_COPY_ISSUE` on `BOOK_ISSUE (CASE WHEN ISSUE_STATUS = 'ISSUED' THEN COPY_ID END)` so a copy can have only one `ISSUED` row at a time.

Prev: [Week 13](week_13_procedures_and_functions.md) | Next: [Week 15](week_15_integration_testing_and_deployment.md)
