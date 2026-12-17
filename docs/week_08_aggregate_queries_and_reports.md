# Week 08 — Aggregate Functions, GROUP BY & Analytical Reports

> **SQL Companion:** [`week_08_aggregate_queries_and_reports.sql`](../sql/week_08_aggregate_queries_and_reports.sql)  
> **Previous:** [Week 07 — Basic Queries & Functions](week_07_basic_queries_and_functions.md) | **Next:** [Week 09 — Joins, Set Operations & Security](week_09_joins_set_operations_and_dcl.md)

---

## 1. Learning Objectives

- Summarize library holdings, circulation volume, and fine revenues with `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`.
- Group rows cleanly with `GROUP BY` and filter aggregated groups with `HAVING`.
- Distinguish between `WHERE` (filters rows *before* grouping) and `HAVING` (filters groups *after* aggregation).
- Build inventory valuation and fine balance reconciliation reports.

---

## 2. `WHERE` vs `HAVING`

| Clause | Stage Executed | Filters | Can Contain Aggregates (`COUNT`, `SUM`)? |
| :--- | :--- | :--- | :---: |
| `WHERE` | Before `GROUP BY` | Individual table rows | No |
| `HAVING` | After `GROUP BY` | Aggregated summary groups | Yes |

```sql
-- Categories having more than 1 catalog title
SELECT C.CATEGORY_NAME, COUNT(B.BOOK_ID) AS TITLE_COUNT
FROM CATEGORY C
JOIN BOOK B ON B.CATEGORY_ID = C.CATEGORY_ID
GROUP BY C.CATEGORY_NAME
HAVING COUNT(B.BOOK_ID) > 1;
```

---

## 3. Core Analytical Reports Implemented

1. **Category Catalog Summary:** `LEFT JOIN BOOK` from `CATEGORY` ensures categories with `0` books still appear (`COUNT(B.BOOK_ID)` counts non-null matches, unlike `COUNT(*)`).
2. **Copy Inventory & Stock Valuation:** Computes total physical copies, available copy counts via conditional `SUM(CASE ...)`, and `B.PRICE * COUNT(CP.COPY_ID)` per title.
3. **Active Loans per Member:** Groups active `'ISSUED'` rows in `BOOK_ISSUE` by member.
4. **Overdue Exposure Report:** Counts active past-due loans and sums total overdue days.
5. **Fine Reconciliation Ledger:** Joins `FINE` to `FINE_PAYMENT` (`LEFT JOIN`) to calculate `ASSESSED_AMOUNT`, `PAID_AMOUNT`, and `OUTSTANDING_BALANCE` per fine.

---

**Previous:** [Week 07 — Basic Queries & Functions](week_07_basic_queries_and_functions.md) | **Next:** [Week 09 — Joins, Set Operations & Security](week_09_joins_set_operations_and_dcl.md)
