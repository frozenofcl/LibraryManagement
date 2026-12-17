# Week 07 — Basic SQL Queries, Operators & Built-in Functions

> **SQL Companion:** [`week_07_basic_queries_and_functions.sql`](../sql/week_07_basic_queries_and_functions.sql)  
> **Previous:** [Week 06 — Sample Data & DML](week_06_dml_and_sample_data.md) | **Next:** [Week 08 — Aggregate Queries & Reports](week_08_aggregate_queries_and_reports.md)

---

## 1. Learning Objectives

- Filter and sort library records using `WHERE`, comparison, logical, and `ORDER BY` clauses.
- Apply SQL special operators: `BETWEEN ... AND`, `IN`, `LIKE` (`%`, `_`), and `IS NULL`.
- Compute derived fields with arithmetic expressions and `CASE` expressions.
- Use Oracle built-in **Character**, **Number**, **Date**, **Conversion**, and **NULL-handling** functions.

---

## 2. Special SQL Operators

| Operator | Meaning | Library Query Example |
| :--- | :--- | :--- |
| `BETWEEN a AND b` | Inclusive range filter | `WHERE PRICE BETWEEN 500 AND 800` |
| `IN (list)` | Matches any value in set | `WHERE CATEGORY_ID IN (1, 2, 5)` |
| `LIKE 'pattern'` | Pattern matching (`%` = 0+ chars, `_` = 1 char) | `WHERE TITLE LIKE '%Database%'` |
| `IS NULL` | Tests missing values (`= NULL` never works!) | `WHERE EMAIL IS NULL` |

---

## 3. Built-in Oracle Functions Reference

### Character Functions
- `UPPER()`, `LOWER()`, `INITCAP()` — standardize text casing for search or display.
- `LENGTH()`, `SUBSTR(s, pos, len)`, `INSTR(s, sub)`, `TRIM()` — inspect and slice member numbers or book titles.
- `NVL(EMAIL, 'Email not provided')` — substitute readable defaults for `NULL` columns.

### Number & Date Functions
- `ROUND(n, d)`, `TRUNC(n, d)`, `MOD(m, n)`, `ABS(n)`
- `SYSDATE`, `ADD_MONTHS(d, n)`, `LAST_DAY(d)`, `NEXT_DAY(d, 'MONDAY')`, `MONTHS_BETWEEN(d1, d2)`
- **Overdue calculation:** `GREATEST(TRUNC(SYSDATE) - TRUNC(DUE_DATE), 0)` safely returns `0` when not yet overdue.

### Explicit Type Conversion
- `TO_CHAR(JOIN_DATE, 'DD-MON-YYYY')` — format dates for readable output.
- `TO_DATE('15-DEC-2026', 'DD-MON-YYYY')` — parse formatted strings into Oracle `DATE`.
- `TO_NUMBER('1250')` — convert numeric text to `NUMBER`.

---

## 4. Conditional Display with `CASE`

```sql
SELECT ACCESSION_NO,
       COPY_STATUS,
       CASE COPY_STATUS
           WHEN 'AVAILABLE' THEN 'Ready on shelf'
           WHEN 'ISSUED'    THEN 'Checked out to member'
           WHEN 'DAMAGED'   THEN 'Sent for repair'
           ELSE 'Not circulating'
       END AS INVENTORY_NOTE
FROM BOOK_COPY;
```

---

**Previous:** [Week 06 — Sample Data & DML](week_06_dml_and_sample_data.md) | **Next:** [Week 08 — Aggregate Queries & Reports](week_08_aggregate_queries_and_reports.md)
