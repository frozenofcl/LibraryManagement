-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 03 : ER MODELING, CARDINALITY MAPPING and 3NF NORMALIZATION
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Week 02 conceptual entity inventory
-- =============================================================================
--
-- Week 3 validates the ER-to-Relational mapping rules and the functional
-- dependency decomposition from Unnormalized Form (UNF) -> 1NF -> 2NF -> 3NF.
-- See diagrams/er_diagram.png and diagrams/relational_schema.png for visuals.
-- =============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET LINESIZE 180;
SET PAGESIZE 100;

BEGIN
    DBMS_OUTPUT.PUT_LINE('=================================================================');
    DBMS_OUTPUT.PUT_LINE(' WEEK 03 - NORMALIZATION and CARDINALITY VERIFICATION SUMMARY');
    DBMS_OUTPUT.PUT_LINE('=================================================================');
    DBMS_OUTPUT.PUT_LINE(' [1NF] Atomicity and No Repeating Groups:');
    DBMS_OUTPUT.PUT_LINE('   - Split Member full name into FIRST_NAME + LAST_NAME.');
    DBMS_OUTPUT.PUT_LINE('   - Moved multi-valued authors out of BOOK into BOOK_AUTHOR.');
    DBMS_OUTPUT.PUT_LINE('   - Moved multi-copy stock tracking into individual BOOK_COPY rows.');
    DBMS_OUTPUT.PUT_LINE(' [2NF] Eliminate Partial Dependencies:');
    DBMS_OUTPUT.PUT_LINE('   - Composite key (BOOK_ID, AUTHOR_ID) in BOOK_AUTHOR has no');
    DBMS_OUTPUT.PUT_LINE('     non-key columns depending on only one side of the key.');
    DBMS_OUTPUT.PUT_LINE(' [3NF] Eliminate Transitive Dependencies:');
    DBMS_OUTPUT.PUT_LINE('   - Extracted CATEGORY, PUBLISHER, APP_ROLE, LIBRARY_POLICY.');
    DBMS_OUTPUT.PUT_LINE('   - Separated FINE assessment and FINE_PAYMENT ledger entries.');
    DBMS_OUTPUT.PUT_LINE('-----------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE(' Cardinality Matrix:');
    DBMS_OUTPUT.PUT_LINE('   CATEGORY (1:N) BOOK            PUBLISHER (1:N) BOOK');
    DBMS_OUTPUT.PUT_LINE('   BOOK (M:N) AUTHOR [BOOK_AUTHOR] BOOK (1:N) BOOK_COPY');
    DBMS_OUTPUT.PUT_LINE('   MEMBER (1:N) BOOK_ISSUE        BOOK_COPY (1:N) BOOK_ISSUE');
    DBMS_OUTPUT.PUT_LINE('   MEMBER (0..1:0..1) USER_ACCOUNT APP_ROLE (1:N) USER_ACCOUNT');
    DBMS_OUTPUT.PUT_LINE('   BOOK_ISSUE (1:0..1) BOOK_RETURN BOOK_ISSUE (1:0..1) FINE');
    DBMS_OUTPUT.PUT_LINE('   FINE (1:N) FINE_PAYMENT');
    DBMS_OUTPUT.PUT_LINE('=================================================================');
END;
/

-- Query existing constraints if tables have already been created
SELECT TABLE_NAME, CONSTRAINT_NAME, CONSTRAINT_TYPE, STATUS
FROM USER_CONSTRAINTS
WHERE TABLE_NAME IN (
    'CATEGORY','PUBLISHER','AUTHOR','BOOK','BOOK_AUTHOR','BOOK_COPY',
    'MEMBER','APP_ROLE','USER_ACCOUNT','LIBRARY_POLICY','BOOK_ISSUE',
    'BOOK_RETURN','FINE','FINE_PAYMENT'
)
ORDER BY TABLE_NAME, CONSTRAINT_TYPE, CONSTRAINT_NAME;
