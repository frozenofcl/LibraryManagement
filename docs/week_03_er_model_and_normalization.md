# Week 03: ER Model & 3NF Normalization

SQL: [week_03_er_model_and_normalization.sql](../sql/week_03_er_model_and_normalization.sql) | Output: [PDF](../output/week_03_output.pdf)

![ER Diagram](../diagrams/er_diagram.png)

## ER-to-Relational Mapping

- Strong entities become tables with their primary key (`BOOK`, `MEMBER`).
- `1:N` relationships put the parent PK as an FK on the child (`CATEGORY.CATEGORY_ID` -> `BOOK.CATEGORY_ID`).
- `0..1:0..1` uses a `UNIQUE` FK on the optional table (`USER_ACCOUNT.MEMBER_ID`).
- `1:0..1` uses a `NOT NULL UNIQUE` FK on the child (`BOOK_RETURN.ISSUE_ID`, `FINE.ISSUE_ID`).
- `M:N` uses a junction table with a composite PK (`BOOK_AUTHOR(BOOK_ID, AUTHOR_ID)`).

## Relationships

| Parent | Child | Cardinality | Foreign Key |
| :--- | :--- | :---: | :--- |
| `CATEGORY` | `BOOK` | `1:N` | `BOOK.CATEGORY_ID` |
| `PUBLISHER` | `BOOK` | `1:N` | `BOOK.PUBLISHER_ID` |
| `BOOK` | `BOOK_AUTHOR` | `1:N` | `BOOK_AUTHOR.BOOK_ID` |
| `AUTHOR` | `BOOK_AUTHOR` | `1:N` | `BOOK_AUTHOR.AUTHOR_ID` |
| `BOOK` | `BOOK_COPY` | `1:N` | `BOOK_COPY.BOOK_ID` |
| `BOOK_COPY` | `BOOK_ISSUE` | `1:N` | `BOOK_ISSUE.COPY_ID` |
| `MEMBER` | `BOOK_ISSUE` | `1:N` | `BOOK_ISSUE.MEMBER_ID` |
| `MEMBER` | `USER_ACCOUNT` | `0..1:0..1` | `USER_ACCOUNT.MEMBER_ID` |
| `APP_ROLE` | `USER_ACCOUNT` | `1:N` | `USER_ACCOUNT.ROLE_ID` |
| `USER_ACCOUNT` | `BOOK_ISSUE` | `1:N` | `BOOK_ISSUE.ISSUED_BY` |
| `USER_ACCOUNT` | `BOOK_RETURN` | `1:N` | `BOOK_RETURN.RECEIVED_BY` |
| `USER_ACCOUNT` | `FINE_PAYMENT` | `1:N` | `FINE_PAYMENT.RECEIVED_BY` |
| `BOOK_ISSUE` | `BOOK_RETURN` | `1:0..1` | `BOOK_RETURN.ISSUE_ID` |
| `BOOK_ISSUE` | `FINE` | `1:0..1` | `FINE.ISSUE_ID` |
| `FINE` | `FINE_PAYMENT` | `1:N` | `FINE_PAYMENT.FINE_ID` |

## Normalization (UNF to 3NF)

Starting from a flat unnormalized log with repeating CSV fields (`author_names_csv`, `accession_nos_csv`, `payment_amounts_csv`) and `member_full_name`:

- 1NF: split `member_full_name` into `FIRST_NAME` and `LAST_NAME`; move repeating authors to `BOOK_AUTHOR`, copies to `BOOK_COPY`, and payments to `FINE_PAYMENT`.
- 2NF: remove partial dependencies on composite keys. `BOOK_AUTHOR(BOOK_ID, AUTHOR_ID)` holds only the two keys, while book and author details stay in `BOOK` and `AUTHOR`.
- 3NF: remove transitive dependencies by splitting out `CATEGORY`, `PUBLISHER`, `APP_ROLE`, `LIBRARY_POLICY`, and separating `BOOK_RETURN`, `FINE`, and `FINE_PAYMENT`.

![Relational Schema](../diagrams/relational_schema.png)

Prev: [Week 02](week_02_entities_and_database_architecture.md) | Next: [Week 04](week_04_oracle_environment_and_setup.md)
