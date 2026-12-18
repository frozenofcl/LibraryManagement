# Week 01: Requirement Analysis & SRS

SQL: [week_01_requirement_analysis.sql](../sql/week_01_requirement_analysis.sql) | Output: [PDF](../output/week_01_output.pdf)

## Why a Database

Paper registers and spreadsheets run into duplicate member entries, no copy-level tracking (accession numbers, shelf locations, damaged or lost state), manual fine calculation errors, double-issued books, and no access control. Moving to Oracle SQL and PL/SQL puts the rules directly inside the database.

## Actors

- Admin: manages roles, user accounts, and `LIBRARY_POLICY` settings.
- Librarian: maintains catalog/copies, registers members, handles issues, returns, and fine payments.
- Member (Student/Faculty): searches books and views own loans and fines.
- DBA: sets up `LIBRARY_TS`, schemas, roles, and backups in `XEPDB1`.

## Modules & Tables

- Catalog & Copies: `CATEGORY`, `PUBLISHER`, `AUTHOR`, `BOOK`, `BOOK_AUTHOR`, `BOOK_COPY`
- Members & Accounts: `MEMBER`, `APP_ROLE`, `USER_ACCOUNT`
- Circulation & Policy: `LIBRARY_POLICY`, `BOOK_ISSUE`, `BOOK_RETURN`
- Fines & Payments: `FINE`, `FINE_PAYMENT`

## Core Rules

- Only `ACTIVE` members can borrow, and only `AVAILABLE` copies can be issued.
- One physical copy (`COPY_ID`) can have at most one open `ISSUED` loan at a time.
- `DUE_DATE >= ISSUE_DATE`, using `LIBRARY_POLICY.LOAN_DAYS`.
- Active loans per member cannot exceed `LIBRARY_POLICY.MAX_ACTIVE_LOANS`.
- Late returns create a fine: `(RETURN_DATE - DUE_DATE) * FINE_PER_DAY`.
- Total payments in `FINE_PAYMENT` for a fine cannot exceed `FINE.AMOUNT`.

Next: [Week 02](week_02_entities_and_database_architecture.md)
