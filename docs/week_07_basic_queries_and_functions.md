# Week 07: Basic Queries, Operators & Functions

SQL: [week_07_basic_queries_and_functions.sql](../sql/week_07_basic_queries_and_functions.sql) | Output: [PDF](../output/week_07_output.pdf)

## Filtering & Operators

- Comparison and boolean logic (`=`, `AND`, `NOT`, `ORDER BY`).
- `BETWEEN 500 AND 800`, `IN (1, 2, 5)`, `LIKE '%Database%'`, `LIKE 'O%'`, and `EMAIL IS NULL`.
- Arithmetic expressions (10% discount price, `GREATEST(TRUNC(SYSDATE) - TRUNC(DUE_DATE), 0)` for overdue days).
- `CASE` expressions mapping `MEMBER.STATUS` and `BOOK_COPY.COPY_STATUS` to readable labels.

## Built-in Oracle Functions

- Character: `UPPER`, `LOWER`, `INITCAP`, `LENGTH`, `SUBSTR`, `INSTR`, `TRIM`, `NVL`.
- Number & Date: `ROUND`, `TRUNC`, `MOD`, `ABS`, `SYSDATE`, `ADD_MONTHS`, `LAST_DAY`, `NEXT_DAY`, `MONTHS_BETWEEN`.
- Conversion: `TO_CHAR`, `TO_DATE`, `TO_NUMBER`.

The script also includes a commented `ACCEPT` / `&P_CAT_ID` substitution variable example at the end.

Prev: [Week 06](week_06_dml_and_sample_data.md) | Next: [Week 08](week_08_aggregate_queries_and_reports.md)
