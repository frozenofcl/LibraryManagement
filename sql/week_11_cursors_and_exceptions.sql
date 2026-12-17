-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 11 : PL/SQL CURSORS and EXCEPTION HANDLING
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Weeks 05 and 06 executed
-- =============================================================================
--
-- Demonstrates implicit cursor attributes, explicit cursors (OPEN/FETCH/CLOSE),
-- cursor FOR loops, parameterized cursors, SYS_REFCURSOR, SELECT FOR UPDATE
-- with WHERE CURRENT OF, predefined exceptions, and user-defined exceptions.
-- =============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET LINESIZE 180;
SET FEEDBACK ON;

-- ---------------------------------------------------------------------------
-- 1. IMPLICIT CURSOR ATTRIBUTES (SQL%FOUND, SQL%NOTFOUND, SQL%ROWCOUNT)
-- ---------------------------------------------------------------------------
BEGIN
    UPDATE BOOK_COPY
    SET LOCATION_CODE = 'RACK-A1'
    WHERE BOOK_ID = 1;

    DBMS_OUTPUT.PUT_LINE('Copies updated: ' || SQL%ROWCOUNT);
    IF SQL%FOUND THEN
        DBMS_OUTPUT.PUT_LINE('SQL%FOUND is TRUE.');
    END IF;
    ROLLBACK;

    UPDATE BOOK_COPY
    SET LOCATION_CODE = 'RACK-Z9'
    WHERE BOOK_ID = 99999;

    IF SQL%NOTFOUND THEN
        DBMS_OUTPUT.PUT_LINE('SQL%NOTFOUND is TRUE (no matching book ID 99999).');
    END IF;
END;
/

-- ---------------------------------------------------------------------------
-- 2. EXPLICIT CURSOR (DECLARE -> OPEN -> FETCH -> CLOSE)
-- ---------------------------------------------------------------------------
DECLARE
    CURSOR C_AVAILABLE_COPIES IS
        SELECT CP.ACCESSION_NO, B.TITLE, CP.LOCATION_CODE
        FROM BOOK_COPY CP
        JOIN BOOK B ON B.BOOK_ID = CP.BOOK_ID
        WHERE CP.COPY_STATUS = 'AVAILABLE'
        ORDER BY CP.ACCESSION_NO;

    V_ACCESSION BOOK_COPY.ACCESSION_NO%TYPE;
    V_TITLE     BOOK.TITLE%TYPE;
    V_LOCATION  BOOK_COPY.LOCATION_CODE%TYPE;
BEGIN
    OPEN C_AVAILABLE_COPIES;
    LOOP
        FETCH C_AVAILABLE_COPIES INTO V_ACCESSION, V_TITLE, V_LOCATION;
        EXIT WHEN C_AVAILABLE_COPIES%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(V_ACCESSION || ' | ' || V_TITLE || ' | ' || V_LOCATION);
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Total available copies fetched: ' || C_AVAILABLE_COPIES%ROWCOUNT);
    CLOSE C_AVAILABLE_COPIES;
END;
/

-- ---------------------------------------------------------------------------
-- 3. CURSOR FOR LOOP and PARAMETERIZED CURSOR
-- ---------------------------------------------------------------------------
DECLARE
    CURSOR C_MEMBER_LOANS(P_MEMBER_ID NUMBER) IS
        SELECT I.ISSUE_ID, B.TITLE, I.ISSUE_DATE, I.DUE_DATE, I.ISSUE_STATUS
        FROM BOOK_ISSUE I
        JOIN BOOK_COPY CP ON CP.COPY_ID = I.COPY_ID
        JOIN BOOK B       ON B.BOOK_ID = CP.BOOK_ID
        WHERE I.MEMBER_ID = P_MEMBER_ID
        ORDER BY I.ISSUE_DATE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Loan History for Member 1 ---');
    FOR REC IN C_MEMBER_LOANS(1) LOOP
        DBMS_OUTPUT.PUT_LINE('Issue #' || REC.ISSUE_ID || ' | ' || REC.TITLE ||
                             ' | Due: ' || TO_CHAR(REC.DUE_DATE, 'DD-MON-YYYY') ||
                             ' | Status: ' || REC.ISSUE_STATUS);
    END LOOP;
END;
/

-- ---------------------------------------------------------------------------
-- 4. CURSOR VARIABLE (SYS_REFCURSOR)
-- ---------------------------------------------------------------------------
DECLARE
    V_BOOK_CV SYS_REFCURSOR;
    V_BOOK_ID BOOK.BOOK_ID%TYPE;
    V_TITLE   BOOK.TITLE%TYPE;
    V_PRICE   BOOK.PRICE%TYPE;
BEGIN
    OPEN V_BOOK_CV FOR
        SELECT BOOK_ID, TITLE, PRICE
        FROM BOOK
        ORDER BY PRICE DESC;

    DBMS_OUTPUT.PUT_LINE('--- Books Sorted by Price (SYS_REFCURSOR) ---');
    LOOP
        FETCH V_BOOK_CV INTO V_BOOK_ID, V_TITLE, V_PRICE;
        EXIT WHEN V_BOOK_CV%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(V_BOOK_ID || ' - ' || V_TITLE || ' (Rs. ' || V_PRICE || ')');
    END LOOP;
    CLOSE V_BOOK_CV;
END;
/

-- ---------------------------------------------------------------------------
-- 5. SELECT ... FOR UPDATE and WHERE CURRENT OF (Safe Rollback Demo)
-- ---------------------------------------------------------------------------
DECLARE
    CURSOR C_CAT1_BOOKS IS
        SELECT BOOK_ID, TITLE, PRICE
        FROM BOOK
        WHERE CATEGORY_ID = 1
        FOR UPDATE;
BEGIN
    FOR REC IN C_CAT1_BOOKS LOOP
        UPDATE BOOK
        SET PRICE = PRICE + 25
        WHERE CURRENT OF C_CAT1_BOOKS;
        DBMS_OUTPUT.PUT_LINE('Temporarily repriced: ' || REC.TITLE);
    END LOOP;
    -- Roll back after loop completes so demo does not alter catalog prices
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Repricing demo rolled back cleanly.');
END;
/

-- ---------------------------------------------------------------------------
-- 6. PREDEFINED and USER-DEFINED EXCEPTION HANDLING
-- ---------------------------------------------------------------------------
DECLARE
    V_TITLE BOOK.TITLE%TYPE;
    V_TEST  NUMBER;
BEGIN
    -- Trigger NO_DATA_FOUND
    BEGIN
        SELECT TITLE INTO V_TITLE FROM BOOK WHERE BOOK_ID = 99999;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Handled NO_DATA_FOUND: Book 99999 does not exist.');
    END;

    -- Trigger TOO_MANY_ROWS
    BEGIN
        SELECT TITLE INTO V_TITLE FROM BOOK;
    EXCEPTION
        WHEN TOO_MANY_ROWS THEN
            DBMS_OUTPUT.PUT_LINE('Handled TOO_MANY_ROWS: Query returned multiple books.');
    END;

    -- Trigger ZERO_DIVIDE
    BEGIN
        V_TEST := 100 / 0;
    EXCEPTION
        WHEN ZERO_DIVIDE THEN
            DBMS_OUTPUT.PUT_LINE('Handled ZERO_DIVIDE: Cannot divide by zero.');
    END;

    -- Trigger DUP_VAL_ON_INDEX
    BEGIN
        INSERT INTO CATEGORY (CATEGORY_ID, CATEGORY_NAME) VALUES (1, 'Duplicate Category');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('Handled DUP_VAL_ON_INDEX: Category ID 1 already exists.');
    END;
END;
/

-- User-defined exception checking member borrowing eligibility
DECLARE
    E_MEMBER_NOT_ACTIVE EXCEPTION;
    V_MEMBER_NO MEMBER.MEMBER_NO%TYPE;
    V_STATUS    MEMBER.STATUS%TYPE;
BEGIN
    SELECT MEMBER_NO, STATUS
    INTO V_MEMBER_NO, V_STATUS
    FROM MEMBER
    WHERE MEMBER_ID = 4; -- Member 4 is SUSPENDED in sample data

    IF V_STATUS <> 'ACTIVE' THEN
        RAISE E_MEMBER_NOT_ACTIVE;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Member ' || V_MEMBER_NO || ' is eligible.');
EXCEPTION
    WHEN E_MEMBER_NOT_ACTIVE THEN
        DBMS_OUTPUT.PUT_LINE('Business Rule Alert: Member ' || V_MEMBER_NO ||
                             ' cannot borrow (Status = ' || V_STATUS || ').');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Unexpected error (' || SQLCODE || '): ' || SQLERRM);
END;
/
