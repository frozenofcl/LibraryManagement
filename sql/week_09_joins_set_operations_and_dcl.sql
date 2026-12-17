-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 09 : RELATIONAL JOINS, SET OPERATORS and DATABASE SECURITY (DCL)
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Weeks 05 and 06 executed
-- =============================================================================
--
-- Covers INNER, LEFT/RIGHT/FULL OUTER, SELF, NATURAL, and CROSS joins;
-- set operators UNION, UNION ALL, INTERSECT, MINUS; Oracle role/privilege
-- management (GRANT/REVOKE); and Oracle data dictionary inspection.
-- =============================================================================

SET DEFINE OFF;
SET PAGESIZE 100;
SET LINESIZE 180;
SET FEEDBACK ON;

-- ---------------------------------------------------------------------------
-- 1. RELATIONAL JOINS
-- ---------------------------------------------------------------------------
-- 1.1 INNER JOIN: Book catalog with category and publisher
SELECT B.BOOK_ID,
       B.TITLE,
       C.CATEGORY_NAME,
       P.PUBLISHER_NAME,
       B.PRICE
FROM BOOK B
INNER JOIN CATEGORY C ON C.CATEGORY_ID = B.CATEGORY_ID
LEFT JOIN PUBLISHER P ON P.PUBLISHER_ID = B.PUBLISHER_ID
ORDER BY B.BOOK_ID;

-- 1.2 Multi-table JOIN resolving M:N BOOK <-> AUTHOR and physical BOOK_COPY
SELECT B.TITLE,
       A.AUTHOR_NAME,
       CP.ACCESSION_NO,
       CP.LOCATION_CODE,
       CP.COPY_STATUS
FROM BOOK B
JOIN BOOK_AUTHOR BA ON BA.BOOK_ID = B.BOOK_ID
JOIN AUTHOR A       ON A.AUTHOR_ID = BA.AUTHOR_ID
JOIN BOOK_COPY CP   ON CP.BOOK_ID = B.BOOK_ID
ORDER BY B.TITLE, A.AUTHOR_NAME, CP.ACCESSION_NO;

-- 1.3 LEFT OUTER JOIN: All members including those who never borrowed a book
SELECT M.MEMBER_NO,
       M.FIRST_NAME,
       M.STATUS,
       I.ISSUE_ID,
       I.ISSUE_STATUS
FROM MEMBER M
LEFT OUTER JOIN BOOK_ISSUE I ON I.MEMBER_ID = M.MEMBER_ID
ORDER BY M.MEMBER_ID, I.ISSUE_ID;

-- 1.4 RIGHT OUTER JOIN: All user accounts matched to member profiles (including admin)
SELECT M.MEMBER_NO,
       M.FIRST_NAME,
       U.USER_ID,
       U.USERNAME,
       R.ROLE_NAME
FROM MEMBER M
RIGHT OUTER JOIN USER_ACCOUNT U ON U.MEMBER_ID = M.MEMBER_ID
JOIN APP_ROLE R ON R.ROLE_ID = U.ROLE_ID
ORDER BY U.USER_ID;

-- 1.5 FULL OUTER JOIN: Members and portal user accounts matched together
SELECT M.MEMBER_NO,
       M.FIRST_NAME,
       U.USERNAME,
       U.ACCOUNT_STATUS
FROM MEMBER M
FULL OUTER JOIN USER_ACCOUNT U ON U.MEMBER_ID = M.MEMBER_ID
ORDER BY M.MEMBER_NO NULLS LAST, U.USERNAME;

-- 1.6 SELF JOIN: Pairs of books sharing the same category
SELECT B1.TITLE AS BOOK_ONE,
       B2.TITLE AS BOOK_TWO,
       B1.CATEGORY_ID
FROM BOOK B1
JOIN BOOK B2
  ON B1.CATEGORY_ID = B2.CATEGORY_ID
 AND B1.BOOK_ID < B2.BOOK_ID
ORDER BY B1.CATEGORY_ID, B1.BOOK_ID;

-- 1.7 NATURAL JOIN (demonstration only — explicit ON clauses preferred in production)
-- Note: BOOK and BOOK_AUTHOR share only BOOK_ID; whereas CATEGORY and BOOK
--       both contain DESCRIPTION, which would silently produce an unintended join.
SELECT BOOK_ID, TITLE, AUTHOR_ID
FROM BOOK NATURAL JOIN BOOK_AUTHOR
ORDER BY BOOK_ID, AUTHOR_ID;

-- 1.8 CROSS JOIN: Cartesian product of categories and roles
SELECT C.CATEGORY_NAME, R.ROLE_NAME
FROM CATEGORY C CROSS JOIN APP_ROLE R
ORDER BY C.CATEGORY_NAME, R.ROLE_NAME;

-- ---------------------------------------------------------------------------
-- 2. SET OPERATORS (UNION, UNION ALL, INTERSECT, MINUS)
-- ---------------------------------------------------------------------------
-- UNION: Unique member IDs who are either STUDENT or have borrowed a book
SELECT MEMBER_ID FROM MEMBER WHERE MEMBER_TYPE = 'STUDENT'
UNION
SELECT MEMBER_ID FROM BOOK_ISSUE
ORDER BY MEMBER_ID;

-- UNION ALL: Preserves duplicates across both sets
SELECT MEMBER_ID FROM MEMBER WHERE MEMBER_TYPE = 'STUDENT'
UNION ALL
SELECT MEMBER_ID FROM BOOK_ISSUE;

-- INTERSECT: Members who have both issued AND returned at least one book
SELECT I.MEMBER_ID
FROM BOOK_ISSUE I
INTERSECT
SELECT I.MEMBER_ID
FROM BOOK_RETURN R
JOIN BOOK_ISSUE I ON I.ISSUE_ID = R.ISSUE_ID;

-- MINUS: Active members who have NOT yet borrowed any book
SELECT MEMBER_ID
FROM MEMBER
WHERE STATUS = 'ACTIVE'
MINUS
SELECT MEMBER_ID
FROM BOOK_ISSUE;

-- ---------------------------------------------------------------------------
-- 3. ROLES, OBJECT PRIVILEGES and DCL (Run as LIB_ADMIN after Week 04 setup)
-- ---------------------------------------------------------------------------
/*
-- Create application database roles
CREATE ROLE LIB_READ_ROLE;
CREATE ROLE LIB_STAFF_ROLE;

-- Grant read-only catalog access to LIB_READ_ROLE
GRANT SELECT ON CATEGORY  TO LIB_READ_ROLE;
GRANT SELECT ON PUBLISHER TO LIB_READ_ROLE;
GRANT SELECT ON AUTHOR    TO LIB_READ_ROLE;
GRANT SELECT ON BOOK      TO LIB_READ_ROLE;
GRANT SELECT ON BOOK_COPY TO LIB_READ_ROLE;

-- Grant staff role read role + circulation DML privileges
GRANT LIB_READ_ROLE TO LIB_STAFF_ROLE;
GRANT SELECT, INSERT, UPDATE ON MEMBER       TO LIB_STAFF_ROLE;
GRANT SELECT, INSERT, UPDATE ON BOOK_ISSUE   TO LIB_STAFF_ROLE;
GRANT SELECT, INSERT         ON BOOK_RETURN  TO LIB_STAFF_ROLE;
GRANT SELECT, INSERT, UPDATE ON FINE         TO LIB_STAFF_ROLE;
GRANT SELECT, INSERT         ON FINE_PAYMENT TO LIB_STAFF_ROLE;

-- Assign roles to Oracle users created in Week 04
GRANT LIB_READ_ROLE  TO LIB_VIEWER;
GRANT LIB_STAFF_ROLE TO LIB_STAFF;

-- Demonstrate revoking an individual privilege
REVOKE UPDATE ON MEMBER FROM LIB_STAFF_ROLE;
GRANT  UPDATE ON MEMBER TO   LIB_STAFF_ROLE;
*/

-- ---------------------------------------------------------------------------
-- 4. DATA DICTIONARY INSPECTION
-- ---------------------------------------------------------------------------
SELECT TABLE_NAME, TABLESPACE_NAME
FROM USER_TABLES
ORDER BY TABLE_NAME;

SELECT INDEX_NAME, TABLE_NAME, UNIQUENESS
FROM USER_INDEXES
ORDER BY TABLE_NAME, INDEX_NAME;
