# Week 08: Aggregate Functions & Reports

SQL: [week_08_aggregate_queries_and_reports.sql](../sql/week_08_aggregate_queries_and_reports.sql) | Output: [PDF](../output/week_08_output.pdf)

## `WHERE` vs `HAVING`

- `WHERE` filters individual rows before `GROUP BY` and cannot use aggregate functions.
- `HAVING` filters grouped rows after `GROUP BY` (for example, `HAVING COUNT(B.BOOK_ID) > 1`).

## Queries Included

1. Total counts and min/max/avg/sum price across `BOOK`, `BOOK_COPY`, and `MEMBER`.
2. Books per category using `LEFT JOIN` so empty categories still appear with `0`.
3. Categories with more than one title (`HAVING`), copy counts by `COPY_STATUS`, and stock value per title (`PRICE * COUNT(COPY_ID)`).
4. Member breakdown by type/status, active loans per member, and overdue loan summary.
5. Fine totals by `FINE_STATUS`, payment totals by `PAYMENT_MODE`, and balance per fine (`AMOUNT - NVL(SUM(PAID), 0)`).

Prev: [Week 07](week_07_basic_queries_and_functions.md) | Next: [Week 09](week_09_joins_set_operations_and_dcl.md)
