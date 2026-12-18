# Week 02: Entities, Attributes & Three-Schema Architecture

SQL: [week_02_entities_and_attributes.sql](../sql/week_02_entities_and_attributes.sql) | Output: [PDF](../output/week_02_output.pdf)

## Users

- DBA: manages tablespaces, user privileges, performance, and recovery.
- Designers: map requirements to ER diagrams and 3NF tables.
- End Users: circulation staff running fixed transactions, department heads checking reports, and developers running SQL/PL/SQL.

## Three-Schema Architecture

| Level | Purpose | Project Objects |
| :--- | :--- | :--- |
| External | Read views per role | `VW_AVAILABLE_BOOKS`, `VW_CURRENT_ISSUES`, `VW_FINE_BALANCE` |
| Conceptual | Core tables and constraints | 14 tables from Week 05 + `MEMBER_AUDIT` |
| Internal | Storage and indexes | `LIBRARY_TS` datafile, `IDX_*` and `UQ_ACTIVE_COPY_ISSUE` |

- Logical data independence: adding columns to a table like `BOOK_ISSUE` does not break external views.
- Physical data independence: adding indexes like `IDX_BOOK_TITLE` does not change SQL queries or table design.

## Schema vs State

- Schema (intension): the table definitions, keys, and constraints.
- State (extension): the actual rows stored at a given time.

## Attribute Types

- Simple: `BOOK.PRICE`, `BOOK_COPY.COPY_STATUS`
- Composite (split): `MEMBER.FIRST_NAME`, `MEMBER.LAST_NAME`
- Single-valued: `MEMBER.JOIN_DATE`, `BOOK.ISBN`
- Multi-valued (normalized): `BOOK_AUTHOR` for multiple authors, `BOOK_COPY` for multiple copies
- Derived: `OVERDUE_DAYS` (`TRUNC(SYSDATE) - TRUNC(DUE_DATE)`), `BALANCE` in `VW_FINE_BALANCE`
- Key: `BOOK_ID`, `MEMBER_NO`, `ISBN`, `ACCESSION_NO`
- Nullable: `MEMBER.EMAIL`, `USER_ACCOUNT.MEMBER_ID` (null for admin users)

Entities: `CATEGORY`, `PUBLISHER`, `AUTHOR`, `BOOK`, `BOOK_AUTHOR`, `BOOK_COPY`, `MEMBER`, `APP_ROLE`, `USER_ACCOUNT`, `LIBRARY_POLICY`, `BOOK_ISSUE`, `BOOK_RETURN`, `FINE`, `FINE_PAYMENT` (plus `MEMBER_AUDIT` in Week 14).

Prev: [Week 01](week_01_requirement_analysis.md) | Next: [Week 03](week_03_er_model_and_normalization.md)
