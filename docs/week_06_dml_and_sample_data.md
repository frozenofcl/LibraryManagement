# Week 06 — Sample Data Population, DML & Referential Integrity

> **SQL Companion:** [`week_06_dml_sample_data.sql`](../sql/week_06_dml_sample_data.sql)  
> **Previous:** [Week 05 — Core Tables & DDL Constraints](week_05_ddl_tables_and_constraints.md) | **Next:** [Week 07 — Basic Queries & Functions](week_07_basic_queries_and_functions.md)

---

## 1. Learning Objectives

- Populate all 14 normalized tables in parent-first dependency order using `INSERT`.
- Modify and remove records safely using `UPDATE`, `DELETE`, and `WHERE` predicates.
- Observe how Oracle foreign keys enforce referential integrity (`ORA-02292` child record protection).
- Control pending DML changes using `SAVEPOINT`, `ROLLBACK TO`, and `COMMIT`.

---

## 2. Sample Dataset Design

[`week_06_dml_sample_data.sql`](../sql/week_06_dml_sample_data.sql) inserts realistic scenarios across every table so all downstream queries (Weeks 07–15) return rich, meaningful data:

| Table | Seeded Rows | Test Scenarios Covered |
| :--- | :---: | :--- |
| `CATEGORY` | 5 | Database Systems, Programming, Networks, OS, Math |
| `PUBLISHER` | 3 | Tech Press India, Academic Publications, Global Knowledge Press |
| `AUTHOR` | 6 | Includes multi-author textbook (`Elmasri` + `Navathe` on Book 2) |
| `BOOK` | 7 | Price range ₹420 – ₹890, editions, publication years |
| `BOOK_AUTHOR` | 8 | Demonstrates M:N junction (Book 2 linked to 2 authors; Author 1 on 2 books) |
| `BOOK_COPY` | 9 | Copies in `AVAILABLE`, `ISSUED`, and `DAMAGED` states |
| `MEMBER` | 6 | `ACTIVE`, `SUSPENDED`, `STUDENT`, `FACULTY`, `STAFF`, plus `NULL` email test case |
| `APP_ROLE` / `USER_ACCOUNT` | 3 / 4 | `ADMIN`, `LIBRARIAN`, `MEMBER` portal accounts & non-member admin |
| `LIBRARY_POLICY` | 1 | 14-day loan, max 3 active loans, ₹5/day fine, max 1 renewal |
| `BOOK_ISSUE` / `BOOK_RETURN` | 7 / 4 | On-time return, overdue returns, active overdue loans, active future-due loan |
| `FINE` / `FINE_PAYMENT` | 3 / 2 | `PAID` (₹20), `PARTIAL` (₹15 of ₹30 paid), `UNPAID` (₹25) |

---

## 3. Referential Integrity Protection (`ORA-02292` vs `ORA-02291`)

- **Parent Key Missing (`ORA-02291`):** Inserting a `BOOK_ISSUE` with a non-existent `MEMBER_ID` fails because `FK_ISSUE_MEMBER` requires the parent row to exist first.
- **Child Record Found (`ORA-02292`):** Attempting `DELETE FROM MEMBER WHERE MEMBER_ID = 1;` fails because historical `BOOK_ISSUE` rows reference Member 1.

> **Why avoid `ON DELETE CASCADE` on `MEMBER` or `BOOK`?** Cascading deletes would silently wipe financial fine ledgers and borrowing audit trails. Blocking deletion (or marking `STATUS = 'INACTIVE'`) is the safe enterprise design.

---

## 4. DELETE vs TRUNCATE vs DROP

| Command | Category | Removes | Rollback (`ROLLBACK`)? |
| :--- | :---: | :--- | :---: |
| `DELETE FROM tbl WHERE ...` | DML | Selected rows (or all rows without `WHERE`) | **Yes** (before `COMMIT`) |
| `TRUNCATE TABLE tbl` | DDL | All rows quickly, resets high-water mark | **No** (auto-commits) |
| `DROP TABLE tbl` | DDL | Table definition, constraints, indexes, and data | **No** (auto-commits) |

---

**Previous:** [Week 05 — Core Tables & DDL Constraints](week_05_ddl_tables_and_constraints.md) | **Next:** [Week 07 — Basic Queries & Functions](week_07_basic_queries_and_functions.md)
