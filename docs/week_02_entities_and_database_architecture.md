# Week 02 — Entities, Attributes & Database Architecture

> **SQL Companion:** [`week_02_entities_and_attributes.sql`](../sql/week_02_entities_and_attributes.sql)  
> **Previous:** [Week 01 — Requirement Analysis & SRS](week_01_requirement_analysis.md) | **Next:** [Week 03 — ER Model & Normalization](week_03_er_model_and_normalization.md)

---

## 1. Learning Objectives

- Classify database system users ("actors on the scene" vs "workers behind the scene").
- Explain **Database Schema** (intension) vs **Database State / Instance** (extension).
- Understand the **ANSI/SPARC Three-Schema Architecture** and **Logical vs Physical Data Independence**.
- Define entity types and classify attributes (simple, composite, single-valued, multi-valued, derived, stored, key, nullable).

---

## 2. Database Users Classification

### Actors on the Scene (Direct Users)
- **Database Administrator (DBA):** Authorizes access, provisions tablespaces, monitors performance, and manages backup/recovery.
- **Database Designers:** Translate business requirements into conceptual ER models and normalized relational schemas.
- **End Users:**
  - *Naïve / Parametric Users:* Execute fixed transactions (e.g., circulation desk staff issuing or returning books).
  - *Casual Users:* Run ad-hoc analytical queries (e.g., department heads checking overdue reports).
  - *Sophisticated Users:* Analysts/engineers writing custom SQL and PL/SQL packages directly.
  - *Stand-alone Users:* Maintain personal/local database tools.
- **System Analysts & Application Programmers:** Specify requirements and build stored PL/SQL modules or application interfaces.

### Workers Behind the Scene
- **DBMS System Designers & Implementers**, **Tool Developers**, and **System Operators / Maintenance Personnel**.

---

## 3. ANSI/SPARC Three-Schema Architecture & Data Independence

| Level | Alias | Responsibility | Oracle Implementation in This Project |
| :--- | :--- | :--- | :--- |
| **External Level** | View Level | Tailored views hiding sensitive/irrelevant columns per role | `VW_AVAILABLE_BOOKS`, `VW_CURRENT_ISSUES`, `VW_FINE_BALANCE` |
| **Conceptual Level** | Logical Level | Full community structure: all 14 core tables, keys & rules | `CREATE TABLE` definitions & constraints (`Week 05`) |
| **Internal Level** | Physical Level | Datafiles, tablespaces, storage blocks & B-tree indexes | `LIBRARY_TS` tablespace & `IDX_*` / `UQ_*` indexes |

### Data Independence
- **Logical Data Independence:** Ability to modify the conceptual schema (e.g., adding `RENEWAL_COUNT` to `BOOK_ISSUE`) without breaking external views or reports (`External ↔ Conceptual`).
- **Physical Data Independence:** Ability to reorganize storage or add indexes (e.g., adding `IDX_BOOK_TITLE`) without altering conceptual tables or SQL queries (`Internal ↔ Conceptual`).

---

## 4. Schema vs Database State

- **Schema (Intension):** The structural blueprint defined during design (`CREATE TABLE`, constraints, relationships). Changes infrequently.
- **State / Instance (Extension):** The snapshot of rows currently stored in the tables at a moment in time. Changes on every `INSERT`, `UPDATE`, or `DELETE`.

---

## 5. Attribute Classification in Our Library Design

| Attribute Type | Definition | Example in Our Oracle Schema |
| :--- | :--- | :--- |
| **Simple (Atomic)** | Cannot be divided further | `BOOK.PRICE`, `BOOK_COPY.COPY_STATUS` |
| **Composite (Decomposed)** | Split into atomic components | `MEMBER.FIRST_NAME` + `MEMBER.LAST_NAME` |
| **Single-valued** | Holds one value per entity row | `MEMBER.JOIN_DATE`, `BOOK.ISBN` |
| **Multi-valued (Normalized)** | Could hold multiple values; normalized to a child table | Multiple authors per book → `BOOK_AUTHOR`; multiple copies → `BOOK_COPY` |
| **Derived** | Computed dynamically from stored columns | `OVERDUE_DAYS` (`TRUNC(SYSDATE) - TRUNC(DUE_DATE)`), `BALANCE` in `VW_FINE_BALANCE` |
| **Key Attribute** | Uniquely identifies each row | `BOOK_ID`, `MEMBER_NO`, `ISBN`, `ACCESSION_NO` |
| **Null-valued** | Optional/unknown value permitted | `MEMBER.EMAIL` (nullable), `USER_ACCOUNT.MEMBER_ID` (NULL for non-member admins) |

---

## 6. Inventory of All 14 Core Entities

1. `CATEGORY` • 2. `PUBLISHER` • 3. `AUTHOR` • 4. `BOOK` • 5. `BOOK_AUTHOR` • 6. `BOOK_COPY` • 7. `MEMBER` • 8. `APP_ROLE` • 9. `USER_ACCOUNT` • 10. `LIBRARY_POLICY` • 11. `BOOK_ISSUE` • 12. `BOOK_RETURN` • 13. `FINE` • 14. `FINE_PAYMENT` *(plus `MEMBER_AUDIT` added in Week 14 for automated trigger auditing).*

---

**Previous:** [Week 01 — Requirement Analysis & SRS](week_01_requirement_analysis.md) | **Next:** [Week 03 — ER Model & Normalization](week_03_er_model_and_normalization.md)
