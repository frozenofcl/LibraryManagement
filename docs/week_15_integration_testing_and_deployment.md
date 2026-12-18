# Week 15: Integration Tests & Final Reports

SQL: [week_15_integration_testing_and_reports.sql](../sql/week_15_integration_testing_and_reports.sql) | Output: [PDF](../output/week_15_output.pdf)

Master runner: [run_all.sql](../sql/run_all.sql)

## Checks Run

1. Object & constraint health: queries `USER_OBJECTS` (`STATUS <> 'VALID'`) and `USER_CONSTRAINTS` (`STATUS <> 'ENABLED'`), expecting 0 rows.
2. Data consistency: checks duplicate `MEMBER_NO`, `ACCESSION_NO`, `ISBN`, multiple open loans per copy, and `BOOK_ISSUE` vs `BOOK_RETURN` mismatches (0 rows each).
3. Negative tests:
   - Zero book price rejected (`ORA-20019`)
   - Fine overpayment rejected (`ORA-20020`)
   - Double issue of Copy 3 rejected (`ORA-20031`)
   - Suspended Member 4 blocked (`ORA-20030`)
4. Live cycle & audit: runs `PKG_CIRCULATION.ISSUE_BOOK` -> `RENEW_BOOK` -> `RETURN_BOOK` on Copy 2 / Member 5, then toggles Member 5 status to confirm `TRG_MEMBER_AUDIT` writes to `MEMBER_AUDIT`.
5. Reports: queries `VW_AVAILABLE_BOOKS`, `VW_CURRENT_ISSUES`, `VW_FINE_BALANCE` and calls `PKG_REPORTS`.

## Key Design Notes

- `BOOK_COPY` is separate from `BOOK` so each physical copy has its own accession number, rack location, and condition (`AVAILABLE`, `ISSUED`, `DAMAGED`, `LOST`).
- `UQ_ACTIVE_COPY_ISSUE` relies on Oracle B-tree indexes ignoring all-`NULL` entries, so multiple `RETURNED` rows per copy are allowed while two `ISSUED` rows fail.
- `TRG_PAYMENT_VALIDATE` uses a compound trigger because querying `FINE_PAYMENT` inside a row-level `FOR EACH ROW` trigger triggers `ORA-04091`.

Prev: [Week 14](week_14_packages_triggers_and_views.md) | Full report: [COMPLETE_PROJECT_DOCUMENTATION.md](COMPLETE_PROJECT_DOCUMENTATION.md)
