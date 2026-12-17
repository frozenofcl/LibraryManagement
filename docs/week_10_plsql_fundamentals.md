# Week 10 — PL/SQL Fundamentals, Control Structures & Embedded SQL

> **SQL Companion:** [`week_10_plsql_fundamentals.sql`](../sql/week_10_plsql_fundamentals.sql)  
> **Previous:** [Week 09 — Joins, Set Operations & Security](week_09_joins_set_operations_and_dcl.md) | **Next:** [Week 11 — Cursors & Exception Handling](week_11_cursors_and_exceptions.md)

---

## 1. Learning Objectives

- Structure anonymous PL/SQL blocks (`DECLARE` / `BEGIN` / `EXCEPTION` / `END; /`).
- Declare variables safely using `CONSTANT`, `%TYPE`, and `%ROWTYPE`.
- Embed SQL (`SELECT INTO`, `UPDATE`) inside PL/SQL and inspect `SQL%ROWCOUNT`.
- Implement branching (`IF–ELSIF–ELSE`, simple & searched `CASE`), iteration (`LOOP`, `WHILE`, `FOR`, `REVERSE FOR`), and nested blocks.

---

## 2. Anatomy of an Oracle PL/SQL Block

```sql
SET SERVEROUTPUT ON;
DECLARE
    -- Optional: variables, constants, %TYPE / %ROWTYPE, cursors, exceptions
BEGIN
    -- Mandatory: procedural statements and embedded SQL
EXCEPTION
    -- Optional: runtime error handlers
END;
/
```

> Note: `/` on a new line tells SQL\*Plus / SQLcl to compile and execute the PL/SQL block buffer.

---

## 3. Anchored Declarations (`%TYPE` and `%ROWTYPE`)

Using `%TYPE` and `%ROWTYPE` preserves **logical data independence** in PL/SQL — if `BOOK.TITLE` expands from `VARCHAR2(250)` to `VARCHAR2(400)`, PL/SQL variables inherit the new length automatically:

```sql
DECLARE
    V_BOOK BOOK%ROWTYPE;
BEGIN
    SELECT * INTO V_BOOK FROM BOOK WHERE BOOK_ID = 1;
    DBMS_OUTPUT.PUT_LINE(V_BOOK.TITLE || ' — Rs. ' || V_BOOK.PRICE);
END;
/
```

---

## 4. Control Flow Covered in `week_10_plsql_fundamentals.sql`

- **`IF / ELSIF / ELSE`:** Evaluates `MEMBER.STATUS` (`ACTIVE` vs `SUSPENDED` vs `INACTIVE`).
- **Simple `CASE`:** Maps `BOOK_COPY.COPY_STATUS` to desk availability status.
- **Searched `CASE`:** Categorizes `BOOK.PRICE` into budget/standard/premium tiers.
- **Loops:** Basic `LOOP ... EXIT WHEN`, `WHILE ... LOOP`, and `FOR ... IN [REVERSE] 1..3 LOOP`.
- **Nested Blocks:** Inner block checks available copy count and executes a rollback-safe `UPDATE` printing `SQL%ROWCOUNT`.

---

**Previous:** [Week 09 — Joins, Set Operations & Security](week_09_joins_set_operations_and_dcl.md) | **Next:** [Week 11 — Cursors & Exception Handling](week_11_cursors_and_exceptions.md)
