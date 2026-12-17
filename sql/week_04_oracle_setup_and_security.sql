-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- WEEK 04 : ORACLE ENVIRONMENT SETUP, TABLESPACES, USERS and PRIVILEGES
-- Target  : Oracle Database 21c XE (XEPDB1) / Oracle 9i+ SQL*Plus
-- Prereq  : Oracle Database installed; DBA privileges for commented DBA block
-- =============================================================================
--
-- IMPORTANT:
--   Section 1 (commented) must be executed by a DBA (e.g., SYS as SYSDBA)
--   connected to the pluggable database XEPDB1 to provision the tablespace
--   and the dedicated application owner LIB_ADMIN.
--   Section 2 runs cleanly as the application schema owner (e.g., LIB_ADMIN).
-- =============================================================================

/*
-- ---------------------------------------------------------------------------
-- SECTION 1: DBA ONLY — Run in XEPDB1 (Adapt file path and strong passwords!)
-- ---------------------------------------------------------------------------
ALTER SESSION SET CONTAINER = XEPDB1;
SHOW CON_NAME;

-- 1.1 Create dedicated tablespace (verify your oradata directory first!)
CREATE TABLESPACE LIBRARY_TS
    DATAFILE 'C:\app\Frozen\product\21c\oradata\XE\XEPDB1\library_ts01.dbf'
    SIZE 50M
    AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- 1.2 Create application schema owner and operational accounts
CREATE USER LIB_ADMIN IDENTIFIED BY "ReplaceWithStrongAdminPwd1!"
    DEFAULT TABLESPACE LIBRARY_TS
    TEMPORARY TABLESPACE TEMP
    QUOTA UNLIMITED ON LIBRARY_TS;

CREATE USER LIB_STAFF IDENTIFIED BY "ReplaceWithStrongStaffPwd1!"
    DEFAULT TABLESPACE LIBRARY_TS
    TEMPORARY TABLESPACE TEMP;

CREATE USER LIB_VIEWER IDENTIFIED BY "ReplaceWithStrongViewerPwd1!"
    DEFAULT TABLESPACE LIBRARY_TS
    TEMPORARY TABLESPACE TEMP;

-- 1.3 Grant minimum required system privileges (Least Privilege Principle)
GRANT CREATE SESSION TO LIB_ADMIN, LIB_STAFF, LIB_VIEWER;
GRANT CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE ROLE TO LIB_ADMIN;

-- Verify created users and tablespaces
SELECT USERNAME, DEFAULT_TABLESPACE, ACCOUNT_STATUS
FROM DBA_USERS
WHERE USERNAME IN ('LIB_ADMIN', 'LIB_STAFF', 'LIB_VIEWER')
ORDER BY USERNAME;

SELECT TABLESPACE_NAME, STATUS, CONTENTS
FROM DBA_TABLESPACES
ORDER BY TABLESPACE_NAME;
*/

-- ---------------------------------------------------------------------------
-- SECTION 2: SCHEMA OWNER SESSION VERIFICATION (Safe to run anytime)
-- ---------------------------------------------------------------------------
SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET FEEDBACK ON;
SET VERIFY OFF;
SET PAGESIZE 100;
SET LINESIZE 180;

-- Check Oracle version, active schema user, and container
SELECT * FROM PRODUCT_COMPONENT_VERSION;

SELECT USER AS ACTIVE_SCHEMA,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS PLUGGABLE_DB
FROM DUAL;

-- Inspect existing tables and objects in current schema
SELECT TABLE_NAME, TABLESPACE_NAME
FROM USER_TABLES
ORDER BY TABLE_NAME;

SELECT OBJECT_TYPE, COUNT(*) AS OBJECT_COUNT
FROM USER_OBJECTS
GROUP BY OBJECT_TYPE
ORDER BY OBJECT_TYPE;
