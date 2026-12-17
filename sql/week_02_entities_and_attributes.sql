-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 02 : ENTITIES, ATTRIBUTES, SCHEMAS and THREE-SCHEMA ARCHITECTURE
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Week 01 environment check
-- =============================================================================
--
-- Week 2 maps SRS requirements into formal Entities, Attributes (simple,
-- composite, single-valued, derived, key), Cardinalities, and maps the
-- ANSI/SPARC Three-Schema Architecture to Oracle database constructs.
-- =============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET LINESIZE 180;
SET PAGESIZE 100;

-- 1. Inspect ANSI/SPARC Three-Schema Layers Available in Current Schema
SELECT 'Conceptual Layer (Tables)' AS ARCHITECTURE_LEVEL,
       COUNT(*) AS OBJECT_COUNT
FROM USER_TABLES
UNION ALL
SELECT 'External Layer (Views)' AS ARCHITECTURE_LEVEL,
       COUNT(*) AS OBJECT_COUNT
FROM USER_VIEWS
UNION ALL
SELECT 'Physical Layer (Indexes)' AS ARCHITECTURE_LEVEL,
       COUNT(*) AS OBJECT_COUNT
FROM USER_INDEXES;

-- 2. Print Conceptual Entity and Attribute Blueprint (14 Core Entities)
BEGIN
    DBMS_OUTPUT.PUT_LINE('=================================================================');
    DBMS_OUTPUT.PUT_LINE(' WEEK 02 - CONCEPTUAL ENTITY INVENTORY (14 CORE ENTITIES)');
    DBMS_OUTPUT.PUT_LINE('=================================================================');
    DBMS_OUTPUT.PUT_LINE('  1. CATEGORY       (CATEGORY_ID PK, CATEGORY_NAME UQ, DESCRIPTION)');
    DBMS_OUTPUT.PUT_LINE('  2. PUBLISHER      (PUBLISHER_ID PK, PUBLISHER_NAME UQ, EMAIL UQ, PHONE, ADDRESS)');
    DBMS_OUTPUT.PUT_LINE('  3. AUTHOR         (AUTHOR_ID PK, AUTHOR_NAME, EMAIL UQ, COUNTRY, BIOGRAPHY)');
    DBMS_OUTPUT.PUT_LINE('  4. BOOK           (BOOK_ID PK, ISBN UQ, TITLE, EDITION, PUBLICATION_YEAR,');
    DBMS_OUTPUT.PUT_LINE('                     LANGUAGE, PRICE, CATEGORY_ID FK, PUBLISHER_ID FK, DESCRIPTION)');
    DBMS_OUTPUT.PUT_LINE('  5. BOOK_AUTHOR    (BOOK_ID PK/FK, AUTHOR_ID PK/FK)');
    DBMS_OUTPUT.PUT_LINE('  6. BOOK_COPY      (COPY_ID PK, BOOK_ID FK, ACCESSION_NO UQ, LOCATION_CODE,');
    DBMS_OUTPUT.PUT_LINE('                     COPY_STATUS, ACQUIRED_DATE)');
    DBMS_OUTPUT.PUT_LINE('  7. MEMBER         (MEMBER_ID PK, MEMBER_NO UQ, FIRST_NAME, LAST_NAME,');
    DBMS_OUTPUT.PUT_LINE('                     MEMBER_TYPE, DEPARTMENT, EMAIL UQ, PHONE, ADDRESS, JOIN_DATE, STATUS)');
    DBMS_OUTPUT.PUT_LINE('  8. APP_ROLE       (ROLE_ID PK, ROLE_NAME UQ, DESCRIPTION)');
    DBMS_OUTPUT.PUT_LINE('  9. USER_ACCOUNT   (USER_ID PK, USERNAME UQ, PASSWORD_HASH, ROLE_ID FK,');
    DBMS_OUTPUT.PUT_LINE('                     MEMBER_ID FK/UQ, ACCOUNT_STATUS, CREATED_DATE)');
    DBMS_OUTPUT.PUT_LINE(' 10. LIBRARY_POLICY (POLICY_ID PK, POLICY_NAME, LOAN_DAYS, MAX_ACTIVE_LOANS,');
    DBMS_OUTPUT.PUT_LINE('                     FINE_PER_DAY, MAX_RENEWALS, EFFECTIVE_FROM, ACTIVE_FLAG)');
    DBMS_OUTPUT.PUT_LINE(' 11. BOOK_ISSUE     (ISSUE_ID PK, MEMBER_ID FK, COPY_ID FK, ISSUE_DATE,');
    DBMS_OUTPUT.PUT_LINE('                     DUE_DATE, ISSUED_BY FK, ISSUE_STATUS, RENEWAL_COUNT)');
    DBMS_OUTPUT.PUT_LINE(' 12. BOOK_RETURN    (RETURN_ID PK, ISSUE_ID FK/UQ, RETURN_DATE,');
    DBMS_OUTPUT.PUT_LINE('                     RECEIVED_BY FK, COPY_CONDITION, REMARKS)');
    DBMS_OUTPUT.PUT_LINE(' 13. FINE           (FINE_ID PK, ISSUE_ID FK/UQ, ASSESSED_DATE,');
    DBMS_OUTPUT.PUT_LINE('                     OVERDUE_DAYS, AMOUNT, FINE_STATUS)');
    DBMS_OUTPUT.PUT_LINE(' 14. FINE_PAYMENT   (PAYMENT_ID PK, FINE_ID FK, PAYMENT_DATE, AMOUNT,');
    DBMS_OUTPUT.PUT_LINE('                     PAYMENT_MODE, REFERENCE_NO, RECEIVED_BY FK)');
    DBMS_OUTPUT.PUT_LINE('=================================================================');
END;
/
