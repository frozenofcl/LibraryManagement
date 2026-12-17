-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 10 : PL/SQL FUNDAMENTALS, CONTROL STRUCTURES and EMBEDDED SQL
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Weeks 05 and 06 executed
-- =============================================================================
--
-- Demonstrates PL/SQL anonymous block structure, scalar variables, CONSTANTs,
-- %TYPE and %ROWTYPE anchored declarations, SELECT INTO, IF-ELSIF-ELSE,
-- simple and searched CASE, LOOP / WHILE / FOR / REVERSE FOR loops, nested
-- blocks, and embedded DML with SQL%ROWCOUNT.
-- =============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET LINESIZE 180;
SET FEEDBACK ON;

-- ---------------------------------------------------------------------------
-- 1. ANONYMOUS BLOCK, VARIABLES, CONSTANTS and %TYPE
-- ---------------------------------------------------------------------------
DECLARE
    C_PROJECT_NAME CONSTANT VARCHAR2(60) := 'ONLINE LIBRARY MANAGEMENT SYSTEM';
    C_FINE_RATE    CONSTANT NUMBER(6,2)  := 5.00;
    V_BOOK_COUNT   NUMBER(6);
    V_OVERDUE_DAYS NUMBER(4) := 4;
    V_EST_FINE     NUMBER(8,2);
BEGIN
    SELECT COUNT(*) INTO V_BOOK_COUNT FROM BOOK;
    V_EST_FINE := C_FINE_RATE * V_OVERDUE_DAYS;

    DBMS_OUTPUT.PUT_LINE('Project         : ' || C_PROJECT_NAME);
    DBMS_OUTPUT.PUT_LINE('Total Book Titles: ' || V_BOOK_COUNT);
    DBMS_OUTPUT.PUT_LINE('Sample Fine (4d): Rs. ' || V_EST_FINE);
END;
/

-- ---------------------------------------------------------------------------
-- 2. EMBEDDED SELECT INTO WITH %ROWTYPE
-- ---------------------------------------------------------------------------
DECLARE
    V_BOOK BOOK%ROWTYPE;
BEGIN
    SELECT * INTO V_BOOK
    FROM BOOK
    WHERE BOOK_ID = 1;

    DBMS_OUTPUT.PUT_LINE('ISBN  : ' || V_BOOK.ISBN);
    DBMS_OUTPUT.PUT_LINE('Title : ' || V_BOOK.TITLE);
    DBMS_OUTPUT.PUT_LINE('Price : Rs. ' || V_BOOK.PRICE);
END;
/

-- ---------------------------------------------------------------------------
-- 3. CONDITIONAL STATEMENTS: IF / ELSIF / ELSE
-- ---------------------------------------------------------------------------
DECLARE
    V_MEMBER_NO MEMBER.MEMBER_NO%TYPE;
    V_STATUS    MEMBER.STATUS%TYPE;
BEGIN
    SELECT MEMBER_NO, STATUS
    INTO V_MEMBER_NO, V_STATUS
    FROM MEMBER
    WHERE MEMBER_ID = 1;

    IF V_STATUS = 'ACTIVE' THEN
        DBMS_OUTPUT.PUT_LINE('Member ' || V_MEMBER_NO || ' is ACTIVE and eligible to borrow.');
    ELSIF V_STATUS = 'SUSPENDED' THEN
        DBMS_OUTPUT.PUT_LINE('Member ' || V_MEMBER_NO || ' is SUSPENDED from borrowing.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Member ' || V_MEMBER_NO || ' is INACTIVE.');
    END IF;
END;
/

-- ---------------------------------------------------------------------------
-- 4. SIMPLE CASE and SEARCHED CASE STATEMENTS
-- ---------------------------------------------------------------------------
DECLARE
    V_ACCESSION   BOOK_COPY.ACCESSION_NO%TYPE;
    V_COPY_STATUS BOOK_COPY.COPY_STATUS%TYPE;
    V_PRICE       BOOK.PRICE%TYPE;
    V_PRICE_TIER  VARCHAR2(20);
BEGIN
    SELECT CP.ACCESSION_NO, CP.COPY_STATUS, B.PRICE
    INTO V_ACCESSION, V_COPY_STATUS, V_PRICE
    FROM BOOK_COPY CP
    JOIN BOOK B ON B.BOOK_ID = CP.BOOK_ID
    WHERE CP.COPY_ID = 1;

    CASE V_COPY_STATUS
        WHEN 'AVAILABLE' THEN DBMS_OUTPUT.PUT_LINE(V_ACCESSION || ': Ready for issue.');
        WHEN 'ISSUED'    THEN DBMS_OUTPUT.PUT_LINE(V_ACCESSION || ': Currently borrowed.');
        WHEN 'DAMAGED'   THEN DBMS_OUTPUT.PUT_LINE(V_ACCESSION || ': Under repair.');
        ELSE                  DBMS_OUTPUT.PUT_LINE(V_ACCESSION || ': Not circulating.');
    END CASE;

    CASE
        WHEN V_PRICE >= 750 THEN V_PRICE_TIER := 'Premium Reference';
        WHEN V_PRICE >= 500 THEN V_PRICE_TIER := 'Standard Textbook';
        ELSE                     V_PRICE_TIER := 'Budget Edition';
    END CASE;
    DBMS_OUTPUT.PUT_LINE('Book Price Tier : ' || V_PRICE_TIER || ' (Rs. ' || V_PRICE || ')');
END;
/

-- ---------------------------------------------------------------------------
-- 5. ITERATIVE CONSTRUCTS: BASIC LOOP, WHILE LOOP, FOR and NESTED LOOPS
-- ---------------------------------------------------------------------------
DECLARE
    V_COUNTER NUMBER := 1;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Basic LOOP (1..3) ---');
    LOOP
        DBMS_OUTPUT.PUT_LINE('Basic iteration: ' || V_COUNTER);
        V_COUNTER := V_COUNTER + 1;
        EXIT WHEN V_COUNTER > 3;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--- WHILE LOOP (1..3) ---');
    V_COUNTER := 1;
    WHILE V_COUNTER <= 3 LOOP
        DBMS_OUTPUT.PUT_LINE('While iteration: ' || V_COUNTER);
        V_COUNTER := V_COUNTER + 1;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--- REVERSE FOR LOOP (3..1) ---');
    FOR I IN REVERSE 1..3 LOOP
        DBMS_OUTPUT.PUT_LINE('Countdown: ' || I);
    END LOOP;
END;
/

-- ---------------------------------------------------------------------------
-- 6. NESTED BLOCKS and EMBEDDED DML WITH SQL%ROWCOUNT
-- ---------------------------------------------------------------------------
DECLARE
    V_TOTAL_TITLES NUMBER;
BEGIN
    SELECT COUNT(*) INTO V_TOTAL_TITLES FROM BOOK;
    DBMS_OUTPUT.PUT_LINE('Outer block - Total titles: ' || V_TOTAL_TITLES);

    DECLARE
        V_AVAILABLE_COPIES NUMBER;
        V_UPDATED_ROWS     NUMBER;
    BEGIN
        SELECT COUNT(*) INTO V_AVAILABLE_COPIES
        FROM BOOK_COPY
        WHERE COPY_STATUS = 'AVAILABLE';
        DBMS_OUTPUT.PUT_LINE('Inner block - Available copies: ' || V_AVAILABLE_COPIES);

        UPDATE MEMBER
        SET PHONE = '9000099999'
        WHERE MEMBER_ID = 1;

        V_UPDATED_ROWS := SQL%ROWCOUNT;
        DBMS_OUTPUT.PUT_LINE('Inner block - Temporary phone update rows: ' || V_UPDATED_ROWS);
        ROLLBACK;
    END;
END;
/
