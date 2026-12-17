-- =============================================================================
-- ONLINE LIBRARY MANAGEMENT SYSTEM
-- MASTER EXECUTION SCRIPT (SQL*Plus / SQLcl)
-- Target  : Oracle Database 21c XE (XEPDB1)
-- Usage   : Connect as application schema owner (e.g., LIB_ADMIN) inside sql/
--           SQL> @run_all.sql
-- =============================================================================
--
-- Prerequisites:
--   Run the DBA setup block in week_04_oracle_setup_and_security.sql once as
--   SYSDBA in XEPDB1 to provision LIBRARY_TS and LIB_ADMIN.
--   If re-running on an existing LIB_ADMIN schema, uncomment the DROP block in
--   week_05_ddl_tables_and_constraints.sql (and drop old sequences/packages)
--   or run in a fresh schema.
-- =============================================================================

SET DEFINE OFF;

PROMPT =========================================================================
PROMPT  STARTING ONLINE LIBRARY MANAGEMENT SYSTEM (WEEKS 01 - 15)
PROMPT =========================================================================

PROMPT [Week 01] Requirement Analysis and Session Environment Check...
@@week_01_requirement_analysis.sql

PROMPT [Week 02] Entities, Attributes and Architecture Verification...
@@week_02_entities_and_attributes.sql

PROMPT [Week 03] ER Model and 3NF Normalization Summary...
@@week_03_er_model_and_normalization.sql

PROMPT [Week 04] Oracle Environment and Schema Inspection...
@@week_04_oracle_setup_and_security.sql

PROMPT [Week 05] Creating Core Tables and Constraints (DDL)...
@@week_05_ddl_tables_and_constraints.sql

PROMPT [Week 06] Populating Sample Data and DML Transactions...
@@week_06_dml_sample_data.sql

PROMPT [Week 07] Basic Queries, Operators and Built-in Functions...
@@week_07_basic_queries_and_functions.sql

PROMPT [Week 08] Aggregate Functions and Summary Reports...
@@week_08_aggregate_queries_and_reports.sql

PROMPT [Week 09] Joins, Set Operators and Data Dictionary...
@@week_09_joins_set_operations_and_dcl.sql

PROMPT [Week 10] PL/SQL Fundamentals and Control Structures...
@@week_10_plsql_fundamentals.sql

PROMPT [Week 11] Cursors and Exception Handling...
@@week_11_cursors_and_exceptions.sql

PROMPT [Week 12] Transactions and Atomic Circulation Workflows...
@@week_12_transactions_and_workflows.sql

PROMPT [Week 13] Stored Procedures, Functions and Collections...
@@week_13_procedures_and_functions.sql

PROMPT [Week 14] Sequences, Triggers, Packages, Views and Indexes...
@@week_14_sequences_triggers_and_packages.sql

PROMPT [Week 15] Integration Testing and Final Reports...
@@week_15_integration_testing_and_reports.sql

PROMPT =========================================================================
PROMPT  COMPLETED ALL 15 WEEKS SUCCESSFULLY
PROMPT =========================================================================
