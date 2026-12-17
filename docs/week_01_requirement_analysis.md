# Week 01 — Requirement Analysis & Software Requirement Specification (SRS)

> **SQL Companion:** [`week_01_requirement_analysis.sql`](../sql/week_01_requirement_analysis.sql)  
> **Target Environment:** Oracle Database 21c XE (`XEPDB1`) / SQL\*Plus / SQLcl  
> **Next:** [Week 02 — Entities, Attributes & Database Architecture](week_02_entities_and_database_architecture.md)

---

## 1. Learning Objectives

- Analyze the operational workflow of a college library before writing database code.
- Identify system stakeholders, functional modules, inputs, outputs, and business rules.
- Map real-world library requirements directly to relational database entities.
- Produce a structured Software Requirement Specification (SRS) baseline for design.

---

## 2. Problem Statement & Motivation

Maintaining library operations through paper registers or disconnected spreadsheets causes recurring operational problems:

- Duplicate member registrations and inconsistent contact records.
- Inability to track **individual physical copies** (`ACCESSION_NO`, shelf rack location, and damaged/lost status) separately from catalog titles.
- Manual calculation errors for due dates and overdue fines.
- Concurrent double-lending risks when copy availability is not enforced atomically.
- Lack of role-based access control and audit trails for sensitive actions.

The **Online Library Management System** solves these issues using a centralized **Oracle SQL & PL/SQL** database that enforces integrity rules, automates circulation workflows, and generates live reports.

---

## 3. System Stakeholders & Actors

| Actor | Role in Library | Primary Database Capabilities |
| :--- | :--- | :--- |
| **Administrator** | System & policy owner | Manage user accounts, roles, and active `LIBRARY_POLICY` rules |
| **Librarian** | Daily circulation staff | Register members, manage catalog/copies, issue/return books, collect fines |
| **Student / Faculty** | Library borrower (`MEMBER`) | Search catalog, check copy availability, view active loans & fine balance |
| **Database Administrator (DBA)** | Infrastructure & security | Provision tablespaces, Oracle accounts, roles, backups, and recovery |

---

## 4. Major Functional Modules

1. **Catalog & Physical Inventory:** Categories, publishers, authors, book titles (ISBN, price, edition), M:N authorship, and copy-level accession tracking.
2. **Member & Portal Account Management:** Student/faculty/staff profiles linked optionally (`0..1`) to login accounts (`USER_ACCOUNT`) and roles (`APP_ROLE`).
3. **Circulation & Policy Engine:** Loan issuance, policy-governed renewals, returns with copy condition inspection, and automated overdue calculations.
4. **Fine Assessment & Payment Ledger:** Overdue fine tracking supporting full, partial, or waived settlements across cash, card, UPI, and bank modes.
5. **Reporting & Security:** Views (`VW_AVAILABLE_BOOKS`, `VW_CURRENT_ISSUES`, `VW_FINE_BALANCE`), PL/SQL report packages, audit trails, and least-privilege Oracle roles.

---

## 5. Requirement-to-Entity Mapping

| Business Requirement | Target Oracle Table(s) |
| :--- | :--- |
| Classify books by subject domain | `CATEGORY` |
| Track publishing house metadata | `PUBLISHER` |
| Support multiple authors per book | `AUTHOR`, `BOOK_AUTHOR` |
| Maintain catalog metadata & replacement price | `BOOK` |
| Track each physical copy on library shelves | `BOOK_COPY` |
| Register student, faculty, and staff borrowers | `MEMBER` |
| Authenticate portal/desk users & assign roles | `APP_ROLE`, `USER_ACCOUNT` |
| Configure loan duration, max loans, and daily fine rate | `LIBRARY_POLICY` |
| Record book borrowing & renewal history | `BOOK_ISSUE` |
| Record book return date & physical condition | `BOOK_RETURN` |
| Assess overdue penalties & track partial/full payments | `FINE`, `FINE_PAYMENT` |

---

## 6. Core Business Rules

- Only **`ACTIVE`** members may borrow books; **`SUSPENDED`** or **`INACTIVE`** members are blocked.
- Only **`AVAILABLE`** physical copies (`BOOK_COPY`) may be issued; a copy can have at most **one** active (`ISSUED`) loan at any point in time.
- Every loan must satisfy `DUE_DATE >= ISSUE_DATE`, computed dynamically from `LIBRARY_POLICY.LOAN_DAYS`.
- Active borrowing count per member cannot exceed `LIBRARY_POLICY.MAX_ACTIVE_LOANS`.
- Returning a book past `DUE_DATE` automatically assesses a fine equal to `(RETURN_DATE - DUE_DATE) * FINE_PER_DAY`.
- Cumulative rows in `FINE_PAYMENT` for a single fine cannot exceed `FINE.AMOUNT`.

---

## 7. Practical Deliverable & Verification

Run [`week_01_requirement_analysis.sql`](../sql/week_01_requirement_analysis.sql) in SQL\*Plus / SQLcl to confirm your Oracle session, container (`XEPDB1`), and print the SRS summary checklist.

---

**Next:** [Week 02 — Entities, Attributes & Database Architecture](week_02_entities_and_database_architecture.md)
