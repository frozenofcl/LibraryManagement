# Week 11: Cursors & Exception Handling

SQL: [week_11_cursors_and_exceptions.sql](../sql/week_11_cursors_and_exceptions.sql) | Output: [PDF](../output/week_11_output.pdf)

## Cursors

- Implicit attributes: `SQL%FOUND`, `SQL%NOTFOUND`, `SQL%ROWCOUNT` after DML statements.
- Explicit cursor: `OPEN`, `FETCH`, `EXIT WHEN %NOTFOUND`, `CLOSE` (listing available copies).
- Parameterized cursor `FOR` loop: `C_MEMBER_LOANS(P_MEMBER_ID)`.
- `SYS_REFCURSOR`: dynamic cursor variable reading books sorted by price.
- `SELECT ... FOR UPDATE` with `WHERE CURRENT OF`: temporarily updates Category 1 book prices and runs `ROLLBACK` after the loop ends (committing inside a `FOR UPDATE` loop raises `ORA-01002`).

## Exceptions

- Predefined: `NO_DATA_FOUND` (`ORA-01403`), `TOO_MANY_ROWS` (`ORA-01422`), `ZERO_DIVIDE` (`ORA-01476`), `DUP_VAL_ON_INDEX` (`ORA-00001`), and `WHEN OTHERS`.
- User-defined: `E_MEMBER_NOT_ACTIVE` raised when Member 4 (`SUSPENDED`) is checked.

Prev: [Week 10](week_10_plsql_fundamentals.md) | Next: [Week 12](week_12_transactions_and_workflows.md)
