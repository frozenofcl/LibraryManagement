# Week 09: Joins, Set Operators & Roles (DCL)

SQL: [week_09_joins_set_operations_and_dcl.sql](../sql/week_09_joins_set_operations_and_dcl.sql) | Output: [PDF](../output/week_09_output.pdf)

## Joins

- `INNER JOIN` / multi-table `JOIN`: books with categories, publishers, authors (`BOOK_AUTHOR`), and physical copies (`BOOK_COPY`).
- `LEFT OUTER JOIN`: all members including those with no issues.
- `RIGHT OUTER JOIN` & `FULL OUTER JOIN`: matching `MEMBER` and `USER_ACCOUNT` (including `admin_demo` where `MEMBER_ID` is null).
- `SELF JOIN`: pairs of different books in the same category.
- `NATURAL JOIN`: shown on `BOOK NATURAL JOIN BOOK_AUTHOR` (explicit `ON` is safer when tables share columns like `DESCRIPTION`).
- `CROSS JOIN`: `CATEGORY` x `APP_ROLE`.

## Set Operators

Queries combined with `UNION`, `UNION ALL`, `INTERSECT`, and `MINUS` (such as active members who have not borrowed a book).

## Roles & DCL

The commented DCL block creates two roles for the accounts from Week 04:

- `LIB_READ_ROLE`: `SELECT` on catalog tables (`CATEGORY`, `PUBLISHER`, `AUTHOR`, `BOOK`, `BOOK_COPY`), granted to `LIB_VIEWER`.
- `LIB_STAFF_ROLE`: inherits `LIB_READ_ROLE` plus `MEMBER`, `BOOK_ISSUE`, `BOOK_RETURN`, `FINE`, `FINE_PAYMENT` DML, granted to `LIB_STAFF`.

Ends with `USER_TABLES` and `USER_INDEXES` inspection queries.

Prev: [Week 08](week_08_aggregate_queries_and_reports.md) | Next: [Week 10](week_10_plsql_fundamentals.md)
