-- ============================================
-- STEP 6: Insert Data into L2 Tables (Aggregations)
-- ============================================
-- Flink emits 1 row per event, Paimon merge-engine accumulates
-- Zero Flink state - aggregation happens in Paimon

-- Insert into daily event counts (aggregation)
INSERT INTO paimon_catalog.analytics.events_daily_stats
SELECT
    DATE_FORMAT(event_timestamp, 'yyyy-MM-dd') AS event_date,
    school_id,
    event_name,
    CAST(1 AS BIGINT) AS total_count  -- Paimon SUM aggregates this
FROM default_catalog.default_database.event_source;

-- Insert into orders daily stats (revenue aggregation)
INSERT INTO paimon_catalog.analytics.orders_daily_stats
SELECT
    DATE_FORMAT(event_timestamp, 'yyyy-MM-dd') AS event_date,
    school_id,
    course_id,
    CAST(1 AS BIGINT) AS total_orders,    -- Paimon SUM aggregates
    amount AS total_revenue               -- Paimon SUM aggregates
FROM default_catalog.default_database.event_source;

-- Insert into watch time stats
INSERT INTO paimon_catalog.analytics.watchtime_daily_stats
SELECT
    DATE_FORMAT(event_timestamp, 'yyyy-MM-dd') AS event_date,
    school_id,
    course_id,
    watch_seconds AS total_watch_seconds,  -- Paimon SUM aggregates
    CAST(1 AS BIGINT) AS total_sessions    -- Paimon SUM aggregates
FROM default_catalog.default_database.event_source;
