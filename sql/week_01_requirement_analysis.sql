-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 01 : REQUIREMENT ANALYSIS, SYSTEM SCOPE and BUSINESS RULES
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Active Oracle connection (SQL*Plus / SQL Developer / SQLcl)
-- =============================================================================
--
-- Week 1 focuses on Software Requirement Specification (SRS) and domain
-- discovery before writing DDL tables. This script verifies your Oracle
-- session environment and prints the requirement-to-table mapping summary.
-- =============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET LINESIZE 180;
SET PAGESIZE 100;
SET FEEDBACK ON;

-- 1. Verify Oracle Database Version and Active Session
SELECT BANNER AS ORACLE_VERSION
FROM PRODUCT_COMPONENT_VERSION
WHERE ROWNUM = 1;

SELECT USER AS CURRENT_USER,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS CONTAINER_NAME,
       TO_CHAR(SYSDATE, 'DD-MON-YYYY HH24:MI:SS') AS SESSION_TIME
FROM DUAL;

-- 2. Display Requirement-to-Entity Planning Checklist
BEGIN
    DBMS_OUTPUT.PUT_LINE('=================================================================');
    DBMS_OUTPUT.PUT_LINE(' WEEK 01 - ONLINE LIBRARY MANAGEMENT SYSTEM : SRS SUMMARY');
    DBMS_OUTPUT.PUT_LINE('=================================================================');
    DBMS_OUTPUT.PUT_LINE(' System Actors   : Administrator, Librarian, Student/Faculty, DBA');
    DBMS_OUTPUT.PUT_LINE(' Core Modules    :');
    DBMS_OUTPUT.PUT_LINE('   1. Catalog and Physical Inventory  -> CATEGORY, PUBLISHER, AUTHOR,');
    DBMS_OUTPUT.PUT_LINE('                                       BOOK, BOOK_AUTHOR, BOOK_COPY');
    DBMS_OUTPUT.PUT_LINE('   2. Members and Portal Security     -> MEMBER, APP_ROLE, USER_ACCOUNT');
    DBMS_OUTPUT.PUT_LINE('   3. Circulation and Library Policy  -> BOOK_ISSUE, BOOK_RETURN,');
    DBMS_OUTPUT.PUT_LINE('                                       LIBRARY_POLICY');
    DBMS_OUTPUT.PUT_LINE('   4. Fines and Payment Reconciliation-> FINE, FINE_PAYMENT');
    DBMS_OUTPUT.PUT_LINE('-----------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE(' Key Business Rules:');
    DBMS_OUTPUT.PUT_LINE('   - Only ACTIVE members and AVAILABLE copies can participate in loans.');
    DBMS_OUTPUT.PUT_LINE('   - A physical copy can have at most ONE active issue at a time.');
    DBMS_OUTPUT.PUT_LINE('   - DUE_DATE must be greater than or equal to ISSUE_DATE.');
    DBMS_OUTPUT.PUT_LINE('   - Overdue returns automatically incur fines via LIBRARY_POLICY.');
    DBMS_OUTPUT.PUT_LINE('   - Cumulative payments in FINE_PAYMENT cannot exceed FINE.AMOUNT.');
    DBMS_OUTPUT.PUT_LINE('=================================================================');
END;
/
