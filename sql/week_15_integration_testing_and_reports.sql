-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 15 : SYSTEM INTEGRATION, VALIDATION SUITE and FINAL REPORTS
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 11g+ SQL*Plus
-- Prereq  : Weeks 05 through 14 executed
-- =============================================================================
--
-- End-to-end verification script checking schema integrity, object validity,
-- duplicate keys, active-loan consistency, fine reconciliation, controlled
-- negative tests for triggers/packages, live circulation and audit trigger tests,
-- and final management reports.
-- =============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET LINESIZE 180;
SET PAGESIZE 100;
SET FEEDBACK ON;

-- ---------------------------------------------------------------------------
-- 1. SCHEMA and OBJECT COMPILATION VALIDATION
-- ---------------------------------------------------------------------------
-- Expected: 0 rows (no invalid objects)
SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE STATUS <> 'VALID'
ORDER BY OBJECT_TYPE, OBJECT_NAME;

-- Expected: 0 rows (no disabled constraints)
SELECT CONSTRAINT_NAME, TABLE_NAME, CONSTRAINT_TYPE, STATUS
FROM USER_CONSTRAINTS
WHERE STATUS <> 'ENABLED'
ORDER BY TABLE_NAME, CONSTRAINT_NAME;

-- ---------------------------------------------------------------------------
-- 2. DATA INTEGRITY and BUSINESS-KEY CONSISTENCY CHECKS
-- ---------------------------------------------------------------------------
-- Check duplicate natural keys (Expected: 0 rows each)
SELECT MEMBER_NO, COUNT(*) FROM MEMBER GROUP BY MEMBER_NO HAVING COUNT(*) > 1;
SELECT ACCESSION_NO, COUNT(*) FROM BOOK_COPY GROUP BY ACCESSION_NO HAVING COUNT(*) > 1;
SELECT ISBN, COUNT(*) FROM BOOK GROUP BY ISBN HAVING COUNT(*) > 1;

-- Check active issue uniqueness per copy (Expected: 0 rows)
SELECT COPY_ID, COUNT(*) AS ACTIVE_COUNT
FROM BOOK_ISSUE
WHERE ISSUE_STATUS = 'ISSUED'
GROUP BY COPY_ID
HAVING COUNT(*) > 1;

-- Check ISSUE vs RETURN status consistency (Expected: 0 rows)
SELECT I.ISSUE_ID
FROM BOOK_ISSUE I
WHERE I.ISSUE_STATUS = 'RETURNED'
  AND NOT EXISTS (SELECT 1 FROM BOOK_RETURN R WHERE R.ISSUE_ID = I.ISSUE_ID);

SELECT R.ISSUE_ID
FROM BOOK_RETURN R
JOIN BOOK_ISSUE I ON I.ISSUE_ID = R.ISSUE_ID
WHERE I.ISSUE_STATUS NOT IN ('RETURNED', 'LOST');

-- ---------------------------------------------------------------------------
-- 3. CONTROLLED NEGATIVE TESTS (Verify Triggers, Constraints and Business Rules)
-- ---------------------------------------------------------------------------
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== RUNNING NEGATIVE SECURITY and INTEGRITY TESTS ===');

    -- Test 1: Zero/Negative Book Price rejected by TRG_BOOK_PRICE_CHECK
    BEGIN
        INSERT INTO BOOK (ISBN, TITLE, PRICE, CATEGORY_ID)
        VALUES ('9780000009999', 'Invalid Free Book', 0, 1);
        DBMS_OUTPUT.PUT_LINE('[FAIL] Test 1: Zero price was accepted unexpectedly.');
        ROLLBACK;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[PASS] Test 1 (Price Validation): ' || SQLERRM);
    END;

    -- Test 2: Overpayment rejected by TRG_PAYMENT_VALIDATE compound trigger
    BEGIN
        INSERT INTO FINE_PAYMENT (FINE_ID, AMOUNT, PAYMENT_MODE, RECEIVED_BY)
        VALUES (3, 9999.00, 'CASH', 2);
        DBMS_OUTPUT.PUT_LINE('[FAIL] Test 2: Excessive fine payment was accepted.');
        ROLLBACK;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[PASS] Test 2 (Overpayment Guard): ' || SQLERRM);
    END;

    -- Test 3: Issuing already-issued Copy 3 rejected by PKG_CIRCULATION
    BEGIN
        PKG_CIRCULATION.ISSUE_BOOK(1, 3, 2);
        DBMS_OUTPUT.PUT_LINE('[FAIL] Test 3: Already-issued copy was issued again.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[PASS] Test 3 (Double-Issue Guard): ' || SQLERRM);
    END;

    -- Test 4: Issuing to SUSPENDED Member 4 rejected by PKG_CIRCULATION
    BEGIN
        PKG_CIRCULATION.ISSUE_BOOK(4, 1, 2);
        DBMS_OUTPUT.PUT_LINE('[FAIL] Test 4: Suspended member was allowed to borrow.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[PASS] Test 4 (Suspended Member Guard): ' || SQLERRM);
    END;
END;
/

-- ---------------------------------------------------------------------------
-- 4. LIVE INTEGRATED CIRCULATION and AUDIT TRIGGER TEST
-- ---------------------------------------------------------------------------
-- Issue Copy 2 to Member 5 via PKG_CIRCULATION, renew once, then return cleanly
BEGIN
    PKG_CIRCULATION.ISSUE_BOOK(5, 2, 2);
    DBMS_OUTPUT.PUT_LINE('Issued Copy 2 to Member 5 via PKG_CIRCULATION.');
END;
/

DECLARE
    V_ISSUE_ID BOOK_ISSUE.ISSUE_ID%TYPE;
BEGIN
    SELECT ISSUE_ID INTO V_ISSUE_ID
    FROM BOOK_ISSUE
    WHERE COPY_ID = 2 AND ISSUE_STATUS = 'ISSUED';

    PKG_CIRCULATION.RENEW_BOOK(V_ISSUE_ID);
    DBMS_OUTPUT.PUT_LINE('Renewed Issue #' || V_ISSUE_ID || ' per LIBRARY_POLICY.');

    PKG_CIRCULATION.RETURN_BOOK(2, 2, 'GOOD', 'Week 15 integration test return');
    DBMS_OUTPUT.PUT_LINE('Returned Copy 2 cleanly; copy restored to AVAILABLE.');
END;
/

-- Audit Trigger Test on MEMBER status update (suspend then reactivate Member 5)
UPDATE MEMBER SET STATUS = 'SUSPENDED' WHERE MEMBER_ID = 5;
UPDATE MEMBER SET STATUS = 'ACTIVE'    WHERE MEMBER_ID = 5;
COMMIT;

SELECT AUDIT_ID, MEMBER_ID, ACTION_TYPE, OLD_STATUS, NEW_STATUS,
       TO_CHAR(ACTION_DATE, 'DD-MON-YYYY HH24:MI:SS') AS AUDIT_TIME, ACTION_USER
FROM MEMBER_AUDIT
ORDER BY AUDIT_ID;

-- ---------------------------------------------------------------------------
-- 5. FINAL MANAGEMENT REPORTS and PACKAGE REPORT EXECUTION
-- ---------------------------------------------------------------------------
SELECT * FROM VW_AVAILABLE_BOOKS ORDER BY TITLE;
SELECT * FROM VW_CURRENT_ISSUES  ORDER BY DUE_DATE;
SELECT * FROM VW_FINE_BALANCE    ORDER BY FINE_ID;

BEGIN
    PKG_REPORTS.SHOW_INVENTORY_SUMMARY;
    PKG_REPORTS.SHOW_OVERDUE_BOOKS;
    PKG_REPORTS.SHOW_MEMBER_LOANS(1);
END;
/
