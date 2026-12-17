-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 06 : SAMPLE DATA POPULATION, DML and TRANSACTION PRACTICE
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Week 05 core tables created
-- =============================================================================
--
-- Populates all 14 core tables in parent-first dependency order with rich
-- realistic test scenarios (active loans, overdue loans, partial/paid/unpaid
-- fines, members with and without portal accounts, NULL email test case).
-- Also demonstrates INSERT, UPDATE, DELETE, ORA-02292 FK protection, and
-- SAVEPOINT / ROLLBACK / COMMIT transaction control.
-- =============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET FEEDBACK ON;
SET LINESIZE 180;
SET PAGESIZE 100;

-- ---------------------------------------------------------------------------
-- 1. MASTER and LOOKUP DATA
-- ---------------------------------------------------------------------------
INSERT INTO CATEGORY (CATEGORY_ID, CATEGORY_NAME, DESCRIPTION) VALUES
    (1, 'Database Systems', 'Relational modeling, SQL, PL/SQL, and transaction processing');
INSERT INTO CATEGORY (CATEGORY_ID, CATEGORY_NAME, DESCRIPTION) VALUES
    (2, 'Programming', 'Java, Python, C, and software engineering fundamentals');
INSERT INTO CATEGORY (CATEGORY_ID, CATEGORY_NAME, DESCRIPTION) VALUES
    (3, 'Computer Networks', 'Network protocols, TCP/IP, routing, and security');
INSERT INTO CATEGORY (CATEGORY_ID, CATEGORY_NAME, DESCRIPTION) VALUES
    (4, 'Operating Systems', 'Process scheduling, memory management, and file systems');
INSERT INTO CATEGORY (CATEGORY_ID, CATEGORY_NAME, DESCRIPTION) VALUES
    (5, 'Mathematics', 'Discrete mathematics, statistics, and engineering math');

INSERT INTO PUBLISHER (PUBLISHER_ID, PUBLISHER_NAME, EMAIL, PHONE, ADDRESS) VALUES
    (1, 'Tech Press India', 'contact@techpress.example', '044-28100001', 'Anna Salai, Chennai');
INSERT INTO PUBLISHER (PUBLISHER_ID, PUBLISHER_NAME, EMAIL, PHONE, ADDRESS) VALUES
    (2, 'Academic Publications', 'info@academicpub.example', '0422-2400002', 'Race Course, Coimbatore');
INSERT INTO PUBLISHER (PUBLISHER_ID, PUBLISHER_NAME, EMAIL, PHONE, ADDRESS) VALUES
    (3, 'Global Knowledge Press', 'hello@globalkp.example', '080-41100003', 'MG Road, Bengaluru');

INSERT INTO AUTHOR (AUTHOR_ID, AUTHOR_NAME, EMAIL, COUNTRY, BIOGRAPHY) VALUES
    (1, 'Abraham Silberschatz', 'silberschatz@authors.example', 'USA', 'Co-author of Database System Concepts and Operating System Concepts');
INSERT INTO AUTHOR (AUTHOR_ID, AUTHOR_NAME, EMAIL, COUNTRY, BIOGRAPHY) VALUES
    (2, 'Ramez Elmasri', 'elmasri@authors.example', 'USA', 'Co-author of Fundamentals of Database Systems');
INSERT INTO AUTHOR (AUTHOR_ID, AUTHOR_NAME, EMAIL, COUNTRY, BIOGRAPHY) VALUES
    (3, 'Shamkant B. Navathe', 'navathe@authors.example', 'USA', 'Database researcher and co-author of Fundamentals of Database Systems');
INSERT INTO AUTHOR (AUTHOR_ID, AUTHOR_NAME, EMAIL, COUNTRY, BIOGRAPHY) VALUES
    (4, 'E. Balagurusamy', 'balagurusamy@authors.example', 'India', 'Renowned Indian author of C, Java, and Python programming textbooks');
INSERT INTO AUTHOR (AUTHOR_ID, AUTHOR_NAME, EMAIL, COUNTRY, BIOGRAPHY) VALUES
    (5, 'Andrew S. Tanenbaum', 'tanenbaum@authors.example', 'Netherlands', 'Author of Computer Networks and Modern Operating Systems');
INSERT INTO AUTHOR (AUTHOR_ID, AUTHOR_NAME, EMAIL, COUNTRY, BIOGRAPHY) VALUES
    (6, 'B.S. Grewal', 'grewal@authors.example', 'India', 'Author of Higher Engineering Mathematics');

-- ---------------------------------------------------------------------------
-- 2. BOOKS, BOOK_AUTHOR (M:N), AND PHYSICAL COPIES (BOOK_COPY)
-- ---------------------------------------------------------------------------
INSERT INTO BOOK (BOOK_ID, ISBN, TITLE, EDITION, PUBLICATION_YEAR, LANGUAGE, PRICE, CATEGORY_ID, PUBLISHER_ID, DESCRIPTION) VALUES
    (1, '9780078022159', 'Database System Concepts', '7th', 2020, 'English', 750.00, 1, 1, 'Comprehensive guide to relational databases and SQL');
INSERT INTO BOOK (BOOK_ID, ISBN, TITLE, EDITION, PUBLICATION_YEAR, LANGUAGE, PRICE, CATEGORY_ID, PUBLISHER_ID, DESCRIPTION) VALUES
    (2, '9780133970777', 'Fundamentals of Database Systems', '7th', 2016, 'English', 890.00, 1, 2, 'ER modeling, normalization, SQL, and transaction internals');
INSERT INTO BOOK (BOOK_ID, ISBN, TITLE, EDITION, PUBLICATION_YEAR, LANGUAGE, PRICE, CATEGORY_ID, PUBLISHER_ID, DESCRIPTION) VALUES
    (3, '9789352605064', 'Programming with Java', '6th', 2019, 'English', 520.00, 2, 1, 'Object-oriented programming fundamentals in Java');
INSERT INTO BOOK (BOOK_ID, ISBN, TITLE, EDITION, PUBLICATION_YEAR, LANGUAGE, PRICE, CATEGORY_ID, PUBLISHER_ID, DESCRIPTION) VALUES
    (4, '9789353162368', 'Programming in ANSI C', '8th', 2019, 'English', 420.00, 2, 2, 'Structured programming and pointers in C');
INSERT INTO BOOK (BOOK_ID, ISBN, TITLE, EDITION, PUBLICATION_YEAR, LANGUAGE, PRICE, CATEGORY_ID, PUBLISHER_ID, DESCRIPTION) VALUES
    (5, '9780132126953', 'Computer Networks', '5th', 2011, 'English', 680.00, 3, 3, 'Layered network protocols, switching, and security');
INSERT INTO BOOK (BOOK_ID, ISBN, TITLE, EDITION, PUBLICATION_YEAR, LANGUAGE, PRICE, CATEGORY_ID, PUBLISHER_ID, DESCRIPTION) VALUES
    (6, '9781119456339', 'Operating System Concepts', '10th', 2018, 'English', 790.00, 4, 3, 'Processes, threads, synchronization, and storage');
INSERT INTO BOOK (BOOK_ID, ISBN, TITLE, EDITION, PUBLICATION_YEAR, LANGUAGE, PRICE, CATEGORY_ID, PUBLISHER_ID, DESCRIPTION) VALUES
    (7, '9788193328491', 'Higher Engineering Mathematics', '44th', 2021, 'English', 610.00, 5, 2, 'Linear algebra, calculus, probability, and transforms');

-- Notice Book 2 has TWO authors (demonstrating genuine M:N relationship!)
INSERT INTO BOOK_AUTHOR (BOOK_ID, AUTHOR_ID) VALUES (1, 1);
INSERT INTO BOOK_AUTHOR (BOOK_ID, AUTHOR_ID) VALUES (2, 2);
INSERT INTO BOOK_AUTHOR (BOOK_ID, AUTHOR_ID) VALUES (2, 3);
INSERT INTO BOOK_AUTHOR (BOOK_ID, AUTHOR_ID) VALUES (3, 4);
INSERT INTO BOOK_AUTHOR (BOOK_ID, AUTHOR_ID) VALUES (4, 4);
INSERT INTO BOOK_AUTHOR (BOOK_ID, AUTHOR_ID) VALUES (5, 5);
INSERT INTO BOOK_AUTHOR (BOOK_ID, AUTHOR_ID) VALUES (6, 1);
INSERT INTO BOOK_AUTHOR (BOOK_ID, AUTHOR_ID) VALUES (7, 6);

-- Physical copies (Copies 3, 5, 7 start ISSUED to match active loans below; Copy 9 is DAMAGED)
INSERT INTO BOOK_COPY (COPY_ID, BOOK_ID, ACCESSION_NO, LOCATION_CODE, COPY_STATUS, ACQUIRED_DATE) VALUES
    (1, 1, 'ACC-DBMS-001', 'RACK-A1', 'AVAILABLE', DATE '2026-01-10');
INSERT INTO BOOK_COPY (COPY_ID, BOOK_ID, ACCESSION_NO, LOCATION_CODE, COPY_STATUS, ACQUIRED_DATE) VALUES
    (2, 1, 'ACC-DBMS-002', 'RACK-A1', 'AVAILABLE', DATE '2026-01-10');
INSERT INTO BOOK_COPY (COPY_ID, BOOK_ID, ACCESSION_NO, LOCATION_CODE, COPY_STATUS, ACQUIRED_DATE) VALUES
    (3, 2, 'ACC-FDBS-001', 'RACK-A2', 'ISSUED',    DATE '2026-01-12');
INSERT INTO BOOK_COPY (COPY_ID, BOOK_ID, ACCESSION_NO, LOCATION_CODE, COPY_STATUS, ACQUIRED_DATE) VALUES
    (4, 2, 'ACC-FDBS-002', 'RACK-A2', 'AVAILABLE', DATE '2026-01-12');
INSERT INTO BOOK_COPY (COPY_ID, BOOK_ID, ACCESSION_NO, LOCATION_CODE, COPY_STATUS, ACQUIRED_DATE) VALUES
    (5, 3, 'ACC-JAVA-001', 'RACK-B1', 'ISSUED',    DATE '2026-02-01');
INSERT INTO BOOK_COPY (COPY_ID, BOOK_ID, ACCESSION_NO, LOCATION_CODE, COPY_STATUS, ACQUIRED_DATE) VALUES
    (6, 4, 'ACC-ANSIC-001', 'RACK-B2', 'AVAILABLE', DATE '2026-02-05');
INSERT INTO BOOK_COPY (COPY_ID, BOOK_ID, ACCESSION_NO, LOCATION_CODE, COPY_STATUS, ACQUIRED_DATE) VALUES
    (7, 5, 'ACC-NET-001',  'RACK-C1', 'ISSUED',    DATE '2026-02-10');
INSERT INTO BOOK_COPY (COPY_ID, BOOK_ID, ACCESSION_NO, LOCATION_CODE, COPY_STATUS, ACQUIRED_DATE) VALUES
    (8, 6, 'ACC-OS-001',   'RACK-D1', 'AVAILABLE', DATE '2026-02-15');
INSERT INTO BOOK_COPY (COPY_ID, BOOK_ID, ACCESSION_NO, LOCATION_CODE, COPY_STATUS, ACQUIRED_DATE) VALUES
    (9, 7, 'ACC-MATH-001', 'RACK-E1', 'DAMAGED',   DATE '2026-03-01');

-- ---------------------------------------------------------------------------
-- 3. MEMBERS, ROLES, USER ACCOUNTS and LIBRARY POLICY
-- ---------------------------------------------------------------------------
INSERT INTO MEMBER (MEMBER_ID, MEMBER_NO, FIRST_NAME, LAST_NAME, MEMBER_TYPE, DEPARTMENT, EMAIL, PHONE, ADDRESS, JOIN_DATE, STATUS) VALUES
    (1, '24CT001', 'Arun',    'Kumar',   'STUDENT', 'Computer Technology', 'arun.kumar@college.edu',  '9000010001', 'Erode, TN',      DATE '2026-06-01', 'ACTIVE');
INSERT INTO MEMBER (MEMBER_ID, MEMBER_NO, FIRST_NAME, LAST_NAME, MEMBER_TYPE, DEPARTMENT, EMAIL, PHONE, ADDRESS, JOIN_DATE, STATUS) VALUES
    (2, '24CT002', 'Priya',   'Sharma',  'STUDENT', 'Computer Technology', 'priya.s@college.edu',     '9000010002', 'Salem, TN',      DATE '2026-06-01', 'ACTIVE');
INSERT INTO MEMBER (MEMBER_ID, MEMBER_NO, FIRST_NAME, LAST_NAME, MEMBER_TYPE, DEPARTMENT, EMAIL, PHONE, ADDRESS, JOIN_DATE, STATUS) VALUES
    (3, 'FAC001',  'Meena',   'Rajan',   'FACULTY', 'Computer Science',    'meena.r@college.edu',     '9000010003', 'Erode, TN',      DATE '2026-06-01', 'ACTIVE');
INSERT INTO MEMBER (MEMBER_ID, MEMBER_NO, FIRST_NAME, LAST_NAME, MEMBER_TYPE, DEPARTMENT, EMAIL, PHONE, ADDRESS, JOIN_DATE, STATUS) VALUES
    (4, '24CT003', 'Karthik', 'Murugan', 'STUDENT', 'Computer Technology', 'karthik.m@college.edu',   '9000010004', 'Namakkal, TN',   DATE '2026-06-05', 'SUSPENDED');
INSERT INTO MEMBER (MEMBER_ID, MEMBER_NO, FIRST_NAME, LAST_NAME, MEMBER_TYPE, DEPARTMENT, EMAIL, PHONE, ADDRESS, JOIN_DATE, STATUS) VALUES
    (5, '24CT004', 'Divya',   'Sri',     'STUDENT', 'Computer Technology', NULL,                      '9000010005', 'Tiruppur, TN',   DATE '2026-06-10', 'ACTIVE');
INSERT INTO MEMBER (MEMBER_ID, MEMBER_NO, FIRST_NAME, LAST_NAME, MEMBER_TYPE, DEPARTMENT, EMAIL, PHONE, ADDRESS, JOIN_DATE, STATUS) VALUES
    (6, 'STF001',  'Elango',  'Nataraj', 'STAFF',   'Library Office',      'elango.n@college.edu',    '9000010006', 'Coimbatore, TN', DATE '2026-06-15', 'ACTIVE');

INSERT INTO APP_ROLE (ROLE_ID, ROLE_NAME, DESCRIPTION) VALUES
    (1, 'ADMIN',     'Full system administration and configuration privileges');
INSERT INTO APP_ROLE (ROLE_ID, ROLE_NAME, DESCRIPTION) VALUES
    (2, 'LIBRARIAN', 'Circulation desk operations: issue, return, and fine collection');
INSERT INTO APP_ROLE (ROLE_ID, ROLE_NAME, DESCRIPTION) VALUES
    (3, 'MEMBER',    'Student/faculty portal access for catalog search and loan history');

-- Note: Password hashes below are placeholders for academic database demonstration.
INSERT INTO USER_ACCOUNT (USER_ID, USERNAME, PASSWORD_HASH, ROLE_ID, MEMBER_ID, ACCOUNT_STATUS, CREATED_DATE) VALUES
    (1, 'admin_demo',     'hash_placeholder_admin', 1, NULL, 'ACTIVE', DATE '2026-06-01');
INSERT INTO USER_ACCOUNT (USER_ID, USERNAME, PASSWORD_HASH, ROLE_ID, MEMBER_ID, ACCOUNT_STATUS, CREATED_DATE) VALUES
    (2, 'librarian_demo', 'hash_placeholder_lib',   2, 6,    'ACTIVE', DATE '2026-06-01');
INSERT INTO USER_ACCOUNT (USER_ID, USERNAME, PASSWORD_HASH, ROLE_ID, MEMBER_ID, ACCOUNT_STATUS, CREATED_DATE) VALUES
    (3, 'arun_portal',    'hash_placeholder_m1',    3, 1,    'ACTIVE', DATE '2026-06-02');
INSERT INTO USER_ACCOUNT (USER_ID, USERNAME, PASSWORD_HASH, ROLE_ID, MEMBER_ID, ACCOUNT_STATUS, CREATED_DATE) VALUES
    (4, 'priya_portal',   'hash_placeholder_m2',    3, 2,    'ACTIVE', DATE '2026-06-02');

INSERT INTO LIBRARY_POLICY (POLICY_ID, POLICY_NAME, LOAN_DAYS, MAX_ACTIVE_LOANS, FINE_PER_DAY, MAX_RENEWALS, EFFECTIVE_FROM, ACTIVE_FLAG) VALUES
    (1, 'Standard Academic Loan Policy', 14, 3, 5.00, 1, DATE '2026-01-01', 'Y');

-- ---------------------------------------------------------------------------
-- 4. CIRCULATION TRANSACTIONS, RETURNS, FINES and PAYMENTS
-- ---------------------------------------------------------------------------
-- Issue 1: Returned on time (no fine)
INSERT INTO BOOK_ISSUE (ISSUE_ID, MEMBER_ID, COPY_ID, ISSUE_DATE, DUE_DATE, ISSUED_BY, ISSUE_STATUS, RENEWAL_COUNT) VALUES
    (1, 1, 1, DATE '2026-10-01', DATE '2026-10-15', 2, 'RETURNED', 0);

-- Issue 2: Returned 4 days late -> Rs. 20 fine (PAID in full)
INSERT INTO BOOK_ISSUE (ISSUE_ID, MEMBER_ID, COPY_ID, ISSUE_DATE, DUE_DATE, ISSUED_BY, ISSUE_STATUS, RENEWAL_COUNT) VALUES
    (2, 2, 4, DATE '2026-10-05', DATE '2026-10-19', 2, 'RETURNED', 0);

-- Issue 3: Returned 6 days late -> Rs. 30 fine (PARTIAL payment of Rs. 15)
INSERT INTO BOOK_ISSUE (ISSUE_ID, MEMBER_ID, COPY_ID, ISSUE_DATE, DUE_DATE, ISSUED_BY, ISSUE_STATUS, RENEWAL_COUNT) VALUES
    (3, 3, 6, DATE '2026-10-10', DATE '2026-10-24', 2, 'RETURNED', 0);

-- Issue 4: Returned 5 days late -> Rs. 25 fine (UNPAID)
INSERT INTO BOOK_ISSUE (ISSUE_ID, MEMBER_ID, COPY_ID, ISSUE_DATE, DUE_DATE, ISSUED_BY, ISSUE_STATUS, RENEWAL_COUNT) VALUES
    (4, 1, 8, DATE '2026-10-12', DATE '2026-10-26', 2, 'RETURNED', 1);

-- Issue 5: Currently ISSUED and OVERDUE (Copy 3)
INSERT INTO BOOK_ISSUE (ISSUE_ID, MEMBER_ID, COPY_ID, ISSUE_DATE, DUE_DATE, ISSUED_BY, ISSUE_STATUS, RENEWAL_COUNT) VALUES
    (5, 1, 3, DATE '2026-11-01', DATE '2026-11-15', 2, 'ISSUED', 0);

-- Issue 6: Currently ISSUED and OVERDUE (Copy 5)
INSERT INTO BOOK_ISSUE (ISSUE_ID, MEMBER_ID, COPY_ID, ISSUE_DATE, DUE_DATE, ISSUED_BY, ISSUE_STATUS, RENEWAL_COUNT) VALUES
    (6, 2, 5, DATE '2026-11-20', DATE '2026-12-04', 2, 'ISSUED', 0);

-- Issue 7: Currently ISSUED and active (Copy 7, due in future relative to SYSDATE)
INSERT INTO BOOK_ISSUE (ISSUE_ID, MEMBER_ID, COPY_ID, ISSUE_DATE, DUE_DATE, ISSUED_BY, ISSUE_STATUS, RENEWAL_COUNT) VALUES
    (7, 3, 7, TRUNC(SYSDATE) - 3, TRUNC(SYSDATE) + 11, 2, 'ISSUED', 0);

-- Returns for Issues 1..4
INSERT INTO BOOK_RETURN (RETURN_ID, ISSUE_ID, RETURN_DATE, RECEIVED_BY, COPY_CONDITION, REMARKS) VALUES
    (1, 1, DATE '2026-10-14', 2, 'GOOD', 'Returned before due date');
INSERT INTO BOOK_RETURN (RETURN_ID, ISSUE_ID, RETURN_DATE, RECEIVED_BY, COPY_CONDITION, REMARKS) VALUES
    (2, 2, DATE '2026-10-23', 2, 'GOOD', '4 days overdue');
INSERT INTO BOOK_RETURN (RETURN_ID, ISSUE_ID, RETURN_DATE, RECEIVED_BY, COPY_CONDITION, REMARKS) VALUES
    (3, 3, DATE '2026-10-30', 2, 'GOOD', '6 days overdue');
INSERT INTO BOOK_RETURN (RETURN_ID, ISSUE_ID, RETURN_DATE, RECEIVED_BY, COPY_CONDITION, REMARKS) VALUES
    (4, 4, DATE '2026-10-31', 2, 'GOOD', '5 days overdue');

-- Fines for Issues 2, 3, 4 (at Rs. 5.00/day)
INSERT INTO FINE (FINE_ID, ISSUE_ID, ASSESSED_DATE, OVERDUE_DAYS, AMOUNT, FINE_STATUS) VALUES
    (1, 2, DATE '2026-10-23', 4, 20.00, 'PAID');
INSERT INTO FINE (FINE_ID, ISSUE_ID, ASSESSED_DATE, OVERDUE_DAYS, AMOUNT, FINE_STATUS) VALUES
    (2, 3, DATE '2026-10-30', 6, 30.00, 'PARTIAL');
INSERT INTO FINE (FINE_ID, ISSUE_ID, ASSESSED_DATE, OVERDUE_DAYS, AMOUNT, FINE_STATUS) VALUES
    (3, 4, DATE '2026-10-31', 5, 25.00, 'UNPAID');

-- Payments for Fine 1 (full) and Fine 2 (partial)
INSERT INTO FINE_PAYMENT (PAYMENT_ID, FINE_ID, PAYMENT_DATE, AMOUNT, PAYMENT_MODE, REFERENCE_NO, RECEIVED_BY) VALUES
    (1, 1, DATE '2026-10-23', 20.00, 'CASH', 'RCPT-1001', 2);
INSERT INTO FINE_PAYMENT (PAYMENT_ID, FINE_ID, PAYMENT_DATE, AMOUNT, PAYMENT_MODE, REFERENCE_NO, RECEIVED_BY) VALUES
    (2, 2, DATE '2026-10-30', 15.00, 'UPI',  'UPI-88421', 2);

COMMIT;

-- ---------------------------------------------------------------------------
-- 5. DML PRACTICE: INSERT, UPDATE, DELETE and TRANSACTION ROLLBACK
-- ---------------------------------------------------------------------------
-- Insert temporary test member, update phone, then cleanly delete or rollback
INSERT INTO MEMBER (MEMBER_ID, MEMBER_NO, FIRST_NAME, LAST_NAME, MEMBER_TYPE, DEPARTMENT, EMAIL, PHONE, JOIN_DATE, STATUS) VALUES
    (99, '24CT099', 'Naveen', 'Prakash', 'STUDENT', 'Computer Technology', 'naveen.p@college.edu', '9000010099', SYSDATE, 'ACTIVE');

SAVEPOINT AFTER_TEST_INSERT;

UPDATE MEMBER
SET PHONE = '9888800099'
WHERE MEMBER_ID = 99;

-- Verify uncommitted change within current session
SELECT MEMBER_ID, MEMBER_NO, FIRST_NAME, PHONE
FROM MEMBER
WHERE MEMBER_ID = 99;

-- Undo UPDATE back to SAVEPOINT, then delete the temporary row safely
ROLLBACK TO AFTER_TEST_INSERT;
DELETE FROM MEMBER WHERE MEMBER_ID = 99;
COMMIT;

-- Referential Integrity Demonstration (uncomment to observe ORA-02292):
-- DELETE FROM MEMBER WHERE MEMBER_ID = 1;
-- Expected: ORA-02292: integrity constraint (FK_ISSUE_MEMBER) violated - child record found

-- Verify final populated row counts
SELECT 'CATEGORY' AS TABLE_NAME, COUNT(*) AS ROW_CNT FROM CATEGORY UNION ALL
SELECT 'PUBLISHER', COUNT(*) FROM PUBLISHER UNION ALL
SELECT 'AUTHOR', COUNT(*) FROM AUTHOR UNION ALL
SELECT 'BOOK', COUNT(*) FROM BOOK UNION ALL
SELECT 'BOOK_AUTHOR', COUNT(*) FROM BOOK_AUTHOR UNION ALL
SELECT 'BOOK_COPY', COUNT(*) FROM BOOK_COPY UNION ALL
SELECT 'MEMBER', COUNT(*) FROM MEMBER UNION ALL
SELECT 'APP_ROLE', COUNT(*) FROM APP_ROLE UNION ALL
SELECT 'USER_ACCOUNT', COUNT(*) FROM USER_ACCOUNT UNION ALL
SELECT 'LIBRARY_POLICY', COUNT(*) FROM LIBRARY_POLICY UNION ALL
SELECT 'BOOK_ISSUE', COUNT(*) FROM BOOK_ISSUE UNION ALL
SELECT 'BOOK_RETURN', COUNT(*) FROM BOOK_RETURN UNION ALL
SELECT 'FINE', COUNT(*) FROM FINE UNION ALL
SELECT 'FINE_PAYMENT', COUNT(*) FROM FINE_PAYMENT;
