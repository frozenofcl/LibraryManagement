# Week 13: Procedures, Functions & Collections

SQL: [week_13_procedures_and_functions.sql](../sql/week_13_procedures_and_functions.sql) | Output: [PDF](../output/week_13_output.pdf)

## Functions

- `FN_CALCULATE_FINE(P_DUE_DATE, P_RETURN_DATE)`: returns overdue days * active `LIBRARY_POLICY.FINE_PER_DAY`.
- `FN_FINE_BALANCE(P_FINE_ID)`: returns `FINE.AMOUNT - SUM(FINE_PAYMENT.AMOUNT)`.
- `FN_BOOK_STOCK_VALUE(P_BOOK_ID)`: multiplies `BOOK.PRICE` by active copies (excluding `LOST` and `WITHDRAWN`).

## Procedures

- `PRC_DISPLAY_BOOK(P_BOOK_ID)`: prints title, price, and available copy count.
- `PRC_GET_BOOK_STOCK(P_BOOK_ID, P_AVAILABLE OUT)`: `OUT` parameter example.
- `PRC_APPLY_DISCOUNT(P_PRICE IN OUT, P_DISCOUNT_PCT)`: `IN OUT` parameter example.
- `PRC_REGISTER_MEMBER`, `PRC_ADD_BOOK_COPY`: inserts with `DUP_VAL_ON_INDEX` handling (`ORA-20010`).
- `PRC_ISSUE_BOOK`, `PRC_RETURN_BOOK`, `PRC_RECORD_FINE_PAYMENT`: transactional procedures using `MAX(ID)+1` (replaced in Week 14 by sequence triggers and `PKG_CIRCULATION`).

## Collections

Includes an anonymous block loading `MEMBER` rows into a `RECORD` associative array (`INDEX BY PLS_INTEGER`) and printing them.

Prev: [Week 12](week_12_transactions_and_workflows.md) | Next: [Week 14](week_14_packages_triggers_and_views.md)
