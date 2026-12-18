# Week 06: Sample Data & DML

SQL: [week_06_dml_sample_data.sql](../sql/week_06_dml_sample_data.sql) | Output: [PDF](../output/week_06_output.pdf)

## Seeded Data

The script loads test rows across all 14 tables in parent-first order:

- `CATEGORY` (5), `PUBLISHER` (3), `AUTHOR` (6)
- `BOOK` (7, priced Rs. 420 to 890) and `BOOK_AUTHOR` (8 rows; Book 2 has two authors)
- `BOOK_COPY` (9 copies across `AVAILABLE`, `ISSUED`, and `DAMAGED`)
- `MEMBER` (6 members: `ACTIVE` and `SUSPENDED`, student/faculty/staff, one with `NULL` email)
- `APP_ROLE` (3) and `USER_ACCOUNT` (4, including an admin with `MEMBER_ID = NULL`)
- `LIBRARY_POLICY` (1 row: 14 loan days, max 3 loans, Rs. 5/day fine, max 1 renewal)
- `BOOK_ISSUE` (7), `BOOK_RETURN` (4), `FINE` (3: `PAID`, `PARTIAL`, `UNPAID`), `FINE_PAYMENT` (2)

## Referential Integrity & Transactions

- Missing parent ID raises `ORA-02291`.
- Deleting a referenced parent (such as `MEMBER_ID = 1`) raises `ORA-02292`. We avoid `ON DELETE CASCADE` on `MEMBER` and `BOOK` so historical loan and fine records are not wiped.
- At the end, the script inserts temporary member `99`, tests `SAVEPOINT`, `UPDATE`, `ROLLBACK TO`, `DELETE`, and `COMMIT`, and prints row counts per table.

Prev: [Week 05](week_05_ddl_tables_and_constraints.md) | Next: [Week 07](week_07_basic_queries_and_functions.md)
