-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 07 : BASIC SQL QUERIES, OPERATORS and BUILT-IN ORACLE FUNCTIONS
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Weeks 05 and 06 executed
-- =============================================================================
--
-- Demonstrates SELECT, WHERE, ORDER BY, arithmetic expressions, CASE,
-- special operators (BETWEEN, IN, LIKE, IS NULL), character/number/date/
-- conversion functions, NVL, and SQL*Plus substitution variables.
-- =============================================================================

SET PAGESIZE 100;
SET LINESIZE 180;
SET FEEDBACK ON;

-- ---------------------------------------------------------------------------
-- 1. BASIC FILTERING, COMPARISON and LOGICAL OPERATORS
-- ---------------------------------------------------------------------------
SELECT MEMBER_NO, FIRST_NAME, LAST_NAME, MEMBER_TYPE, STATUS
FROM MEMBER
WHERE STATUS = 'ACTIVE'
ORDER BY MEMBER_NO;

SELECT MEMBER_NO, FIRST_NAME, DEPARTMENT
FROM MEMBER
WHERE MEMBER_TYPE = 'STUDENT'
  AND DEPARTMENT = 'Computer Technology';

SELECT BOOK_ID, TITLE, PRICE, PUBLICATION_YEAR
FROM BOOK
WHERE PRICE BETWEEN 500 AND 800
ORDER BY PRICE DESC;

SELECT BOOK_ID, TITLE, CATEGORY_ID
FROM BOOK
WHERE CATEGORY_ID IN (1, 2, 5);

SELECT BOOK_ID, TITLE
FROM BOOK
WHERE TITLE LIKE '%Database%';

SELECT BOOK_ID, TITLE
FROM BOOK
WHERE TITLE LIKE 'O%';

SELECT MEMBER_NO, FIRST_NAME, EMAIL
FROM MEMBER
WHERE EMAIL IS NULL;

SELECT BOOK_ID, TITLE, CATEGORY_ID
FROM BOOK
WHERE NOT CATEGORY_ID = 1;

-- ---------------------------------------------------------------------------
-- 2. ARITHMETIC EXPRESSIONS and DERIVED COLUMNS
-- ---------------------------------------------------------------------------
SELECT BOOK_ID,
       TITLE,
       PRICE AS ORIGINAL_PRICE,
       ROUND(PRICE * 0.10, 2) AS LIBRARY_DISCOUNT,
       ROUND(PRICE * 0.90, 2) AS DISCOUNTED_PRICE
FROM BOOK
ORDER BY BOOK_ID;

SELECT ISSUE_ID,
       MEMBER_ID,
       DUE_DATE,
       GREATEST(TRUNC(SYSDATE) - TRUNC(DUE_DATE), 0) AS OVERDUE_DAYS
FROM BOOK_ISSUE
WHERE ISSUE_STATUS = 'ISSUED'
ORDER BY DUE_DATE;

-- ---------------------------------------------------------------------------
-- 3. CONDITIONAL DISPLAY WITH CASE EXPRESSIONS
-- ---------------------------------------------------------------------------
SELECT MEMBER_NO,
       FIRST_NAME || ' ' || LAST_NAME AS FULL_NAME,
       STATUS,
       CASE STATUS
           WHEN 'ACTIVE'    THEN 'Eligible to borrow'
           WHEN 'SUSPENDED' THEN 'Borrowing suspended'
           ELSE 'Membership inactive'
       END AS BORROWING_ACCESS
FROM MEMBER
ORDER BY MEMBER_ID;

SELECT ACCESSION_NO,
       LOCATION_CODE,
       COPY_STATUS,
       CASE COPY_STATUS
           WHEN 'AVAILABLE' THEN 'Ready on shelf'
           WHEN 'ISSUED'    THEN 'Checked out to member'
           WHEN 'DAMAGED'   THEN 'Sent for repair'
           WHEN 'LOST'      THEN 'Missing - replacement pending'
           ELSE 'Withdrawn from circulation'
       END AS INVENTORY_NOTE
FROM BOOK_COPY
ORDER BY COPY_ID;

-- ---------------------------------------------------------------------------
-- 4. CHARACTER FUNCTIONS (UPPER, LOWER, INITCAP, LENGTH, SUBSTR, INSTR, TRIM)
-- ---------------------------------------------------------------------------
SELECT BOOK_ID,
       UPPER(TITLE)  AS UPPER_TITLE,
       LOWER(TITLE)  AS LOWER_TITLE,
       INITCAP(TITLE) AS TITLE_CASE,
       LENGTH(TITLE) AS TITLE_LENGTH
FROM BOOK
ORDER BY BOOK_ID;

SELECT MEMBER_NO,
       SUBSTR(FIRST_NAME, 1, 3) AS NAME_PREFIX,
       INSTR(LOWER(FIRST_NAME), 'a') AS FIRST_A_POS,
       TRIM('  ' || MEMBER_NO || '  ') AS TRIMMED_NO,
       NVL(EMAIL, 'Email not provided') AS EMAIL_DISPLAY
FROM MEMBER
ORDER BY MEMBER_ID;

-- ---------------------------------------------------------------------------
-- 5. NUMBER, DATE and CONVERSION FUNCTIONS
-- ---------------------------------------------------------------------------
SELECT ROUND(123.456, 2) AS ROUND_VAL,
       TRUNC(123.456, 2) AS TRUNC_VAL,
       MOD(17, 5)        AS MOD_VAL,
       ABS(-25)          AS ABS_VAL
FROM DUAL;

SELECT SYSDATE AS TODAY,
       ADD_MONTHS(SYSDATE, 1) AS ONE_MONTH_LATER,
       LAST_DAY(SYSDATE) AS MONTH_END,
       NEXT_DAY(SYSDATE, 'MONDAY') AS NEXT_MONDAY,
       ROUND(MONTHS_BETWEEN(SYSDATE, DATE '2026-01-01'), 2) AS MONTHS_SINCE_JAN
FROM DUAL;

SELECT MEMBER_NO,
       FIRST_NAME,
       TO_CHAR(JOIN_DATE, 'DD-MON-YYYY') AS JOINED_ON,
       TO_CHAR(ADD_MONTHS(JOIN_DATE, 12), 'DD-MON-YYYY') AS RENEWAL_DATE
FROM MEMBER
ORDER BY MEMBER_ID;

SELECT TO_CHAR(BOOK_ID) AS BOOK_ID_TEXT,
       TO_DATE('15-DEC-2026', 'DD-MON-YYYY') AS PARSED_DATE,
       TO_NUMBER('1250') + 50 AS NUMERIC_SUM
FROM BOOK
WHERE BOOK_ID = 1;

-- ---------------------------------------------------------------------------
-- 6. SQL*PLUS SUBSTITUTION VARIABLES (Interactive Demonstration)
-- ---------------------------------------------------------------------------
-- Uncomment in SQL*Plus / SQL Developer to test runtime substitution prompts:
-- SET DEFINE ON;
-- ACCEPT P_CAT_ID NUMBER PROMPT 'Enter Category ID (1-5): '
-- SELECT BOOK_ID, TITLE, PRICE FROM BOOK WHERE CATEGORY_ID = &P_CAT_ID;
-- SET DEFINE OFF;
