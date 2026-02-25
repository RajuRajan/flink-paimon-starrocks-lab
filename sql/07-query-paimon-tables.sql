-- ============================================
-- STEP 7: Query Paimon Tables
-- ============================================
-- Query the L1 and L2 tables to see results

USE CATALOG paimon_catalog;
USE analytics;

SET 'sql-client.execution.result-mode' = 'tableau';
SET 'execution.runtime-mode' = 'batch';

-- Query L1: Base events
SELECT * FROM events_base LIMIT 20;

-- Query L1: Unique devices per school (COUNT DISTINCT)
SELECT
    event_date,
    school_id,
    COUNT(*) AS unique_devices  -- This IS COUNT DISTINCT because PK includes device_id
FROM active_devices_dedup
GROUP BY event_date, school_id
ORDER BY event_date DESC, unique_devices DESC
LIMIT 20;

-- Query L1: Unique users per school
SELECT
    event_date,
    school_id,
    COUNT(*) AS unique_users
FROM active_users_dedup
GROUP BY event_date, school_id
ORDER BY event_date DESC, unique_users DESC
LIMIT 20;

-- Query L2: Daily event counts
SELECT * FROM events_daily_stats
ORDER BY event_date DESC, total_count DESC
LIMIT 20;

-- Query L2: Orders stats with avg calculation
SELECT
    event_date,
    school_id,
    course_id,
    total_orders,
    total_revenue,
    ROUND(total_revenue / total_orders, 2) AS avg_order_value
FROM orders_daily_stats
ORDER BY event_date DESC, total_revenue DESC
LIMIT 20;

-- Query L2: Watch time stats
SELECT
    event_date,
    school_id,
    course_id,
    total_watch_seconds,
    total_sessions,
    ROUND(total_watch_seconds / total_sessions, 0) AS avg_watch_seconds
FROM watchtime_daily_stats
ORDER BY event_date DESC, total_watch_seconds DESC
LIMIT 20;
