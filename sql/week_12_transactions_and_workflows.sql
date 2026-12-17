-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 12 : TRANSACTION CONTROL and ATOMIC CIRCULATION WORKFLOWS
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Weeks 05 and 06 executed
-- =============================================================================
--
-- Demonstrates SAVEPOINT, partial ROLLBACK, COMMIT, row-level locking via
-- SELECT ... FOR UPDATE, consistency audits, and complete atomic Issue  and 
-- Return PL/SQL workflows using LIBRARY_POLICY rules.
-- =============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET LINESIZE 180;
SET FEEDBACK ON;

-- ---------------------------------------------------------------------------
-- 1. SAVEPOINT, PARTIAL ROLLBACK and COMMIT PRACTICE
-- ---------------------------------------------------------------------------
SAVEPOINT W12_START;

UPDATE MEMBER SET PHONE = '9111111111' WHERE MEMBER_ID = 1;
SAVEPOINT AFTER_PHONE_EDIT;

UPDATE MEMBER SET STATUS = 'SUSPENDED' WHERE MEMBER_ID = 1;
ROLLBACK TO AFTER_PHONE_EDIT;

SELECT MEMBER_ID, MEMBER_NO, PHONE, STATUS
FROM MEMBER
WHERE MEMBER_ID = 1;

ROLLBACK TO W12_START;
COMMIT;

-- ---------------------------------------------------------------------------
-- 2. TRANSACTION INTEGRITY AUDIT QUERIES (Pre-workflow check)
-- ---------------------------------------------------------------------------
-- Check 1: No physical copy may have more than 1 active ISSUED record
SELECT COPY_ID, COUNT(*) AS ACTIVE_ISSUE_COUNT
FROM BOOK_ISSUE
WHERE ISSUE_STATUS = 'ISSUED'
GROUP BY COPY_ID
HAVING COUNT(*) > 1;

-- Check 2: BOOK_COPY.COPY_STATUS must stay synchronized with active BOOK_ISSUE
SELECT CP.COPY_ID,
       CP.ACCESSION_NO,
       CP.COPY_STATUS,
       COUNT(I.ISSUE_ID) AS ACTIVE_LOAN_COUNT
FROM BOOK_COPY CP
LEFT JOIN BOOK_ISSUE I
  ON I.COPY_ID = CP.COPY_ID
 AND I.ISSUE_STATUS = 'ISSUED'
GROUP BY CP.COPY_ID, CP.ACCESSION_NO, CP.COPY_STATUS
HAVING (CP.COPY_STATUS = 'ISSUED'  AND COUNT(I.ISSUE_ID) <> 1)
    OR (CP.COPY_STATUS <> 'ISSUED' AND COUNT(I.ISSUE_ID) > 0);

-- ---------------------------------------------------------------------------
-- 3. ATOMIC BOOK ISSUE TRANSACTION (Copy 1 -> Member 5, issued by User 2)
-- ---------------------------------------------------------------------------
DECLARE
    V_MEMBER_STATUS MEMBER.STATUS%TYPE;
    V_COPY_STATUS   BOOK_COPY.COPY_STATUS%TYPE;
    V_ACTIVE_LOANS  NUMBER;
    V_MAX_LOANS     LIBRARY_POLICY.MAX_ACTIVE_LOANS%TYPE;
    V_LOAN_DAYS     LIBRARY_POLICY.LOAN_DAYS%TYPE;
    V_ISSUE_ID      NUMBER;
BEGIN
    SELECT STATUS INTO V_MEMBER_STATUS
    FROM MEMBER
    WHERE MEMBER_ID = 5
    FOR UPDATE;

    IF V_MEMBER_STATUS <> 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Member is not ACTIVE.');
    END IF;

    SELECT COPY_STATUS INTO V_COPY_STATUS
    FROM BOOK_COPY
    WHERE COPY_ID = 1
    FOR UPDATE;

    IF V_COPY_STATUS <> 'AVAILABLE' THEN
        RAISE_APPLICATION_ERROR(-20002, 'Physical copy is not AVAILABLE.');
    END IF;

    SELECT COUNT(*) INTO V_ACTIVE_LOANS
    FROM BOOK_ISSUE
    WHERE MEMBER_ID = 5
      AND ISSUE_STATUS = 'ISSUED';

    SELECT MAX_ACTIVE_LOANS, LOAN_DAYS
    INTO V_MAX_LOANS, V_LOAN_DAYS
    FROM LIBRARY_POLICY
    WHERE ACTIVE_FLAG = 'Y'
      AND EFFECTIVE_FROM = (
          SELECT MAX(EFFECTIVE_FROM)
          FROM LIBRARY_POLICY
          WHERE ACTIVE_FLAG = 'Y'
      )
      AND ROWNUM = 1;

    IF V_ACTIVE_LOANS >= V_MAX_LOANS THEN
        RAISE_APPLICATION_ERROR(-20003, 'Member active loan limit exceeded.');
    END IF;

    SELECT NVL(MAX(ISSUE_ID), 0) + 1 INTO V_ISSUE_ID FROM BOOK_ISSUE;

    INSERT INTO BOOK_ISSUE
        (ISSUE_ID, MEMBER_ID, COPY_ID, ISSUE_DATE, DUE_DATE, ISSUED_BY, ISSUE_STATUS, RENEWAL_COUNT)
    VALUES
        (V_ISSUE_ID, 5, 1, TRUNC(SYSDATE), TRUNC(SYSDATE) + V_LOAN_DAYS, 2, 'ISSUED', 0);

    UPDATE BOOK_COPY
    SET COPY_STATUS = 'ISSUED'
    WHERE COPY_ID = 1;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Atomic Issue Committed. Issue ID: ' || V_ISSUE_ID || ' | Copy ID: 1');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Issue rolled back: ' || SQLERRM);
        RAISE;
END;
/

-- ---------------------------------------------------------------------------
-- 4. ATOMIC BOOK RETURN TRANSACTION (Closes the active issue for Copy 1)
-- ---------------------------------------------------------------------------
DECLARE
    V_ISSUE_ID     BOOK_ISSUE.ISSUE_ID%TYPE;
    V_DUE_DATE     BOOK_ISSUE.DUE_DATE%TYPE;
    V_OVERDUE_DAYS NUMBER;
    V_FINE_RATE    LIBRARY_POLICY.FINE_PER_DAY%TYPE;
    V_FINE_AMOUNT  NUMBER(10,2);
    V_RETURN_ID    NUMBER;
    V_FINE_ID      NUMBER;
BEGIN
    SELECT ISSUE_ID, DUE_DATE
    INTO V_ISSUE_ID, V_DUE_DATE
    FROM BOOK_ISSUE
    WHERE COPY_ID = 1
      AND ISSUE_STATUS = 'ISSUED'
    FOR UPDATE;

    V_OVERDUE_DAYS := GREATEST(TRUNC(SYSDATE) - TRUNC(V_DUE_DATE), 0);

    SELECT FINE_PER_DAY INTO V_FINE_RATE
    FROM LIBRARY_POLICY
    WHERE ACTIVE_FLAG = 'Y'
      AND EFFECTIVE_FROM = (
          SELECT MAX(EFFECTIVE_FROM)
          FROM LIBRARY_POLICY
          WHERE ACTIVE_FLAG = 'Y'
      )
      AND ROWNUM = 1;

    SELECT NVL(MAX(RETURN_ID), 0) + 1 INTO V_RETURN_ID FROM BOOK_RETURN;

    INSERT INTO BOOK_RETURN
        (RETURN_ID, ISSUE_ID, RETURN_DATE, RECEIVED_BY, COPY_CONDITION, REMARKS)
    VALUES
        (V_RETURN_ID, V_ISSUE_ID, TRUNC(SYSDATE), 2, 'GOOD', 'Week 12 atomic return workflow');

    UPDATE BOOK_ISSUE
    SET ISSUE_STATUS = 'RETURNED'
    WHERE ISSUE_ID = V_ISSUE_ID;

    UPDATE BOOK_COPY
    SET COPY_STATUS = 'AVAILABLE'
    WHERE COPY_ID = 1;

    V_FINE_AMOUNT := V_OVERDUE_DAYS * V_FINE_RATE;
    IF V_FINE_AMOUNT > 0 THEN
        SELECT NVL(MAX(FINE_ID), 0) + 1 INTO V_FINE_ID FROM FINE;
        INSERT INTO FINE
            (FINE_ID, ISSUE_ID, ASSESSED_DATE, OVERDUE_DAYS, AMOUNT, FINE_STATUS)
        VALUES
            (V_FINE_ID, V_ISSUE_ID, TRUNC(SYSDATE), V_OVERDUE_DAYS, V_FINE_AMOUNT, 'UNPAID');
    END IF;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Atomic Return Committed. Return ID: ' || V_RETURN_ID ||
                         ' | Fine Assessed: Rs. ' || V_FINE_AMOUNT);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('No active issue found for Copy ID 1.');
    WHEN TOO_MANY_ROWS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20004, 'Integrity error: multiple active issues for Copy ID 1.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Return rolled back: ' || SQLERRM);
        RAISE;
END;
/
