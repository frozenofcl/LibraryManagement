# Week 03 — ER Model, Cardinality Mapping & 3NF Normalization

> **SQL Companion:** [`week_03_er_model_and_normalization.sql`](../sql/week_03_er_model_and_normalization.sql)  
> **Diagrams:** [ER Diagram](../diagrams/er_diagram.png) • [3NF Relational Schema](../diagrams/relational_schema.png)  
> **Previous:** [Week 02 — Entities & Architecture](week_02_entities_and_database_architecture.md) | **Next:** [Week 04 — Oracle Environment Setup](week_04_oracle_environment_and_setup.md)

---

## 1. Learning Objectives

- Model real-world entity associations using Entity-Relationship (ER) notation.
- Determine cardinality ratios (`1:1`, `1:N`, `M:N`) and optionality (`0..1`).
- Apply formal ER-to-Relational mapping rules to convert entities into tables.
- Normalize an unnormalized library transaction structure through **1NF → 2NF → 3NF**.

---

## 2. Entity-Relationship Diagram

![Online Library Management System ER Diagram](../diagrams/er_diagram.png)

### ER-to-Relational Mapping Rules Applied

| ER Construct | Relational Mapping Rule | Example in Library Schema |
| :--- | :--- | :--- |
| **Strong Entity** | Becomes a table with its key as `PRIMARY KEY` | `BOOK(BOOK_ID PK)`, `MEMBER(MEMBER_ID PK)` |
| **1:N Relationship** | `PK` of the `1` side migrates as `FK` on the `N` side | `CATEGORY.CATEGORY_ID` → `BOOK.CATEGORY_ID` |
| **0..1 : 0..1 Relationship** | `FK` with a `UNIQUE` constraint placed on the optional side | `USER_ACCOUNT.MEMBER_ID` (`UQ, FK → MEMBER`) |
| **1 : 0..1 Relationship** | `FK` with `NOT NULL UNIQUE` constraint on the child table | `BOOK_RETURN.ISSUE_ID`, `FINE.ISSUE_ID` |
| **M:N Relationship** | Resolved via junction table with composite `(PK, FK)` | `BOOK_AUTHOR(BOOK_ID, AUTHOR_ID)` |

---

## 3. Complete Relationship & Cardinality Matrix

| Parent Entity | Child Entity | Cardinality | Relationship | Foreign Key Column |
| :--- | :--- | :---: | :--- | :--- |
| `CATEGORY` | `BOOK` | `1 : N` | Classifies | `BOOK.CATEGORY_ID` |
| `PUBLISHER` | `BOOK` | `1 : N` | Publishes | `BOOK.PUBLISHER_ID` |
| `BOOK` | `BOOK_AUTHOR` | `1 : N` | Written By | `BOOK_AUTHOR.BOOK_ID` |
| `AUTHOR` | `BOOK_AUTHOR` | `1 : N` | Authored | `BOOK_AUTHOR.AUTHOR_ID` |
| `BOOK` | `BOOK_COPY` | `1 : N` | Has Copy | `BOOK_COPY.BOOK_ID` |
| `BOOK_COPY` | `BOOK_ISSUE` | `1 : N` | Issued In | `BOOK_ISSUE.COPY_ID` |
| `MEMBER` | `BOOK_ISSUE` | `1 : N` | Borrows | `BOOK_ISSUE.MEMBER_ID` |
| `MEMBER` | `USER_ACCOUNT` | `0..1 : 0..1` | Has Account | `USER_ACCOUNT.MEMBER_ID` |
| `APP_ROLE` | `USER_ACCOUNT` | `1 : N` | Role Of | `USER_ACCOUNT.ROLE_ID` |
| `USER_ACCOUNT` | `BOOK_ISSUE` | `1 : N` | Issued By | `BOOK_ISSUE.ISSUED_BY` |
| `USER_ACCOUNT` | `BOOK_RETURN` | `1 : N` | Received By | `BOOK_RETURN.RECEIVED_BY` |
| `USER_ACCOUNT` | `FINE_PAYMENT` | `1 : N` | Collected By | `FINE_PAYMENT.RECEIVED_BY` |
| `BOOK_ISSUE` | `BOOK_RETURN` | `1 : 0..1` | Returned Via | `BOOK_RETURN.ISSUE_ID` |
| `BOOK_ISSUE` | `FINE` | `1 : 0..1` | Incurs | `FINE.ISSUE_ID` |
| `FINE` | `FINE_PAYMENT` | `1 : N` | Settled By | `FINE_PAYMENT.FINE_ID` |

---

## 4. Normalization Step-by-Step (UNF → 1NF → 2NF → 3NF)

Consider an unnormalized library register record (**UNF**):

```text
UNF_LIBRARY_LOG(
    issue_id, issue_date, due_date, member_no, member_full_name, member_email,
    book_id, isbn, title, category_name, publisher_name, publisher_phone,
    author_names_csv, accession_nos_csv, return_date, fine_amount, payment_amounts_csv
)
```

### First Normal Form (1NF) — Atomic Values & No Repeating Groups
- **Problem:** `author_names_csv`, `accession_nos_csv`, `payment_amounts_csv`, and composite `member_full_name` hold multi-valued or non-atomic fields.
- **Resolution:**
  - Split `member_full_name` into atomic `FIRST_NAME` and `LAST_NAME`.
  - Extract repeating authors into `BOOK_AUTHOR`, repeating physical copies into `BOOK_COPY`, and repeating fine installments into `FINE_PAYMENT`.

### Second Normal Form (2NF) — Remove Partial Functional Dependencies
- **Problem:** On composite keys like `(BOOK_ID, AUTHOR_ID)` or `(ISSUE_ID, COPY_ID)`, descriptive attributes depend on only part of the key (`BOOK_ID → TITLE, ISBN`; `AUTHOR_ID → AUTHOR_NAME`).
- **Resolution:**
  - Separate `BOOK`, `AUTHOR`, `BOOK_COPY`, `MEMBER`, and `BOOK_ISSUE` into distinct relations so `BOOK_AUTHOR(BOOK_ID, AUTHOR_ID)` contains only the composite key with zero partial dependencies.

### Third Normal Form (3NF) — Remove Transitive Dependencies
- **Problem:** Non-key attributes depend on other non-key attributes (`category_id → category_name`, `publisher_id → publisher_name, phone`, `role_id → role_name`, `issue_id → return_date / fine`).
- **Resolution:**
  - Extract lookup/reference entities: `CATEGORY`, `PUBLISHER`, `APP_ROLE`, `LIBRARY_POLICY`.
  - Separate circulation lifecycle events cleanly into `BOOK_ISSUE`, `BOOK_RETURN`, `FINE`, and `FINE_PAYMENT`.

---

## 5. Relational Schema Overview (3NF)

![Online Library Management System 3NF Relational Schema](../diagrams/relational_schema.png)

---

**Previous:** [Week 02 — Entities & Architecture](week_02_entities_and_database_architecture.md) | **Next:** [Week 04 — Oracle Environment Setup](week_04_oracle_environment_and_setup.md)
