-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 08 : AGGREGATE FUNCTIONS, GROUP BY, HAVING and ANALYTICAL REPORTS
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Weeks 05 and 06 executed
-- =============================================================================
--
-- Demonstrates COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING, NVL with
-- aggregates, and management-ready library inventory, loan, and fine reports.
-- =============================================================================

SET PAGESIZE 100;
SET DEFINE OFF;
SET LINESIZE 180;
SET FEEDBACK ON;

-- ---------------------------------------------------------------------------
-- 1. SYSTEM-WIDE SCALAR AGGREGATES
-- ---------------------------------------------------------------------------
SELECT COUNT(*) AS TOTAL_BOOK_TITLES FROM BOOK;
SELECT COUNT(*) AS TOTAL_PHYSICAL_COPIES FROM BOOK_COPY;
SELECT COUNT(*) AS TOTAL_MEMBERS FROM MEMBER;
SELECT COUNT(*) AS ACTIVE_MEMBERS FROM MEMBER WHERE STATUS = 'ACTIVE';

SELECT COUNT(*)           AS CATALOG_TITLES,
       SUM(PRICE)         AS SUM_OF_UNIT_PRICES,
       ROUND(AVG(PRICE), 2) AS AVG_BOOK_PRICE,
       MIN(PRICE)         AS LOWEST_PRICE,
       MAX(PRICE)         AS HIGHEST_PRICE
FROM BOOK;

-- ---------------------------------------------------------------------------
-- 2. GROUP BY and HAVING ON CATALOG and INVENTORY
-- ---------------------------------------------------------------------------
-- Books per category (including categories with zero books via LEFT JOIN)
SELECT C.CATEGORY_ID,
       C.CATEGORY_NAME,
       COUNT(B.BOOK_ID) AS TITLE_COUNT,
       NVL(ROUND(AVG(B.PRICE), 2), 0) AS AVG_PRICE
FROM CATEGORY C
LEFT JOIN BOOK B ON B.CATEGORY_ID = C.CATEGORY_ID
GROUP BY C.CATEGORY_ID, C.CATEGORY_NAME
ORDER BY C.CATEGORY_NAME;

-- Categories having more than one book title
SELECT C.CATEGORY_NAME,
       COUNT(B.BOOK_ID) AS TITLE_COUNT
FROM CATEGORY C
JOIN BOOK B ON B.CATEGORY_ID = C.CATEGORY_ID
GROUP BY C.CATEGORY_NAME
HAVING COUNT(B.BOOK_ID) > 1
ORDER BY TITLE_COUNT DESC;

-- Physical copy breakdown by status
SELECT COPY_STATUS,
       COUNT(*) AS COPY_COUNT
FROM BOOK_COPY
GROUP BY COPY_STATUS
ORDER BY COPY_STATUS;

-- Available physical copies and stock valuation per book title
SELECT B.BOOK_ID,
       B.TITLE,
       COUNT(CP.COPY_ID) AS TOTAL_COPIES,
       SUM(CASE WHEN CP.COPY_STATUS = 'AVAILABLE' THEN 1 ELSE 0 END) AS AVAILABLE_COPIES,
       B.PRICE * COUNT(CP.COPY_ID) AS TOTAL_STOCK_VALUE
FROM BOOK B
LEFT JOIN BOOK_COPY CP ON CP.BOOK_ID = B.BOOK_ID
GROUP BY B.BOOK_ID, B.TITLE, B.PRICE
ORDER BY B.BOOK_ID;

-- ---------------------------------------------------------------------------
-- 3. MEMBER, CIRCULATION and OVERDUE ANALYTICS
-- ---------------------------------------------------------------------------
SELECT MEMBER_TYPE,
       STATUS,
       COUNT(*) AS MEMBER_COUNT
FROM MEMBER
GROUP BY MEMBER_TYPE, STATUS
ORDER BY MEMBER_TYPE, STATUS;

-- Active loan count per borrowing member
SELECT M.MEMBER_NO,
       M.FIRST_NAME || ' ' || M.LAST_NAME AS MEMBER_NAME,
       COUNT(I.ISSUE_ID) AS ACTIVE_LOANS
FROM MEMBER M
JOIN BOOK_ISSUE I ON I.MEMBER_ID = M.MEMBER_ID
WHERE I.ISSUE_STATUS = 'ISSUED'
GROUP BY M.MEMBER_NO, M.FIRST_NAME, M.LAST_NAME
ORDER BY ACTIVE_LOANS DESC, M.MEMBER_NO;

-- Overdue summary across all currently issued copies
SELECT COUNT(*) AS OVERDUE_ISSUE_COUNT,
       NVL(SUM(TRUNC(SYSDATE) - TRUNC(DUE_DATE)), 0) AS TOTAL_OVERDUE_DAYS
FROM BOOK_ISSUE
WHERE ISSUE_STATUS = 'ISSUED'
  AND DUE_DATE < TRUNC(SYSDATE);

-- ---------------------------------------------------------------------------
-- 4. FINE and PAYMENT COLLECTION SUMMARIES
-- ---------------------------------------------------------------------------
SELECT FINE_STATUS,
       COUNT(*) AS FINE_COUNT,
       SUM(AMOUNT) AS TOTAL_ASSESSED_AMOUNT
FROM FINE
GROUP BY FINE_STATUS
ORDER BY FINE_STATUS;

SELECT PAYMENT_MODE,
       COUNT(*) AS PAYMENT_COUNT,
       SUM(AMOUNT) AS TOTAL_COLLECTED
FROM FINE_PAYMENT
GROUP BY PAYMENT_MODE
ORDER BY PAYMENT_MODE;

-- Fine-by-fine payment reconciliation summary
SELECT F.FINE_ID,
       F.ISSUE_ID,
       F.AMOUNT AS ASSESSED_AMOUNT,
       NVL(SUM(P.AMOUNT), 0) AS PAID_AMOUNT,
       F.AMOUNT - NVL(SUM(P.AMOUNT), 0) AS OUTSTANDING_BALANCE,
       F.FINE_STATUS
FROM FINE F
LEFT JOIN FINE_PAYMENT P ON P.FINE_ID = F.FINE_ID
GROUP BY F.FINE_ID, F.ISSUE_ID, F.AMOUNT, F.FINE_STATUS
ORDER BY F.FINE_ID;
