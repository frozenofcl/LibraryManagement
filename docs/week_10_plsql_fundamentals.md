# Week 10: PL/SQL Basics & Control Flow

SQL: [week_10_plsql_fundamentals.sql](../sql/week_10_plsql_fundamentals.sql) | Output: [PDF](../output/week_10_output.pdf)

## Block Structure

Anonymous PL/SQL blocks follow `DECLARE ... BEGIN ... EXCEPTION ... END;` terminated by `/` in SQL\*Plus / SQL Developer, with `SET SERVEROUTPUT ON` enabled for `DBMS_OUTPUT.PUT_LINE`.

## Covered in This Script

1. Constants, scalar variables, and `%TYPE` / `%ROWTYPE` declarations (which pick up column type changes automatically).
2. `SELECT INTO` reading `BOOK` and `MEMBER` rows.
3. Branching with `IF / ELSIF / ELSE`, simple `CASE` on `COPY_STATUS`, and searched `CASE` for book price tiers.
4. Loops: basic `LOOP ... EXIT WHEN`, `WHILE`, and `FOR ... IN REVERSE 1..3`.
5. Nested blocks running an `UPDATE` on `MEMBER`, printing `SQL%ROWCOUNT`, and rolling back so sample data stays unchanged.

Prev: [Week 09](week_09_joins_set_operations_and_dcl.md) | Next: [Week 11](week_11_cursors_and_exceptions.md)
