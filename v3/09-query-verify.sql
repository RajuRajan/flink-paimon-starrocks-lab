-- ============================================
-- V3 LOCAL TEST: Step 9 — Verify data in Paimon (batch mode)
-- Run in Flink SQL client
-- ============================================

USE CATALOG lakehouse;
USE analytics;

SET 'execution.runtime-mode' = 'batch';
SET 'sql-client.execution.result-mode' = 'tableau';

-- ---- L1 Paimon tables ----

-- Active users count (aggregation — SUM of n_count)
SELECT d_eventdate, n_school_id, n_user_type, COUNT(*) AS rows, SUM(n_count) AS total_events
FROM l1_active_users_count
GROUP BY d_eventdate, n_school_id, n_user_type
ORDER BY d_eventdate, n_school_id
LIMIT 20;

-- User access (deduplicate — one row per student per day)
SELECT d_event_date, n_school_id, COUNT(*) AS unique_students
FROM l1_user_access
GROUP BY d_event_date, n_school_id
ORDER BY d_event_date, n_school_id
LIMIT 20;

-- Device DAU (L1-dedup — unique students per device per day)
SELECT d_eventdate, n_school_id, n_device_type, COUNT(*) AS unique_students
FROM l1_device_dau
GROUP BY d_eventdate, n_school_id, n_device_type
ORDER BY d_eventdate, n_school_id
LIMIT 20;

-- ---- L2 Paimon tables ----

-- Device DAU count (L2 aggregation — pre-computed COUNT DISTINCT)
SELECT * FROM l2_device_dau
ORDER BY d_eventdate, n_school_id
LIMIT 20;

-- Region DAU count
SELECT * FROM l2_region_dau
ORDER BY d_eventdate, n_school_id
LIMIT 20;

-- ---- Compare L1 vs L2 (should match) ----
-- L1: manual COUNT DISTINCT
SELECT d_eventdate, n_school_id, n_device_type, COUNT(*) AS dau_from_l1
FROM l1_device_dau
GROUP BY d_eventdate, n_school_id, n_device_type
ORDER BY d_eventdate, n_school_id
LIMIT 20;

-- L2: pre-computed COUNT DISTINCT (should equal L1 COUNT(*))
SELECT d_eventdate, n_school_id, n_device_type, n_count AS dau_from_l2
FROM l2_device_dau
ORDER BY d_eventdate, n_school_id
LIMIT 20;
