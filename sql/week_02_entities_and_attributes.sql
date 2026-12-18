-- Week 02: Entities, attributes, and three-schema check
-- Oracle 21c XE (XEPDB1)

-- 1. Check three-schema object counts in current schema
SELECT 'Conceptual Layer (Tables)' AS ARCHITECTURE_LEVEL,
       COUNT(*) AS OBJECT_COUNT
FROM USER_TABLES
UNION ALL
SELECT 'External Layer (Views)' AS ARCHITECTURE_LEVEL,
       COUNT(*) AS OBJECT_COUNT
FROM USER_VIEWS
UNION ALL
SELECT 'Physical Layer (Indexes)' AS ARCHITECTURE_LEVEL,
       COUNT(*) AS OBJECT_COUNT
FROM USER_INDEXES;
