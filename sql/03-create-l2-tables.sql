-- ============================================
-- STEP 3: Create L2 Tables (Aggregations)
-- ============================================
-- L2 tables store aggregated counts and summaries
-- Using merge-engine = 'aggregation' with SUM functions

USE CATALOG paimon_catalog;
USE analytics;

-- L2 Table: Daily event counts (aggregation)
CREATE TABLE IF NOT EXISTS events_daily_stats (
    event_date STRING,
    school_id BIGINT,
    event_name STRING,
    total_count BIGINT,
    PRIMARY KEY (event_date, school_id, event_name) NOT ENFORCED
) WITH (
    'merge-engine' = 'aggregation',
    'fields.total_count.aggregate-function' = 'sum',
    'deletion-vectors.enabled' = 'true',
    'changelog-producer' = 'none',
    'bucket' = '2'
);

-- L2 Table: Orders daily stats (revenue aggregation)
CREATE TABLE IF NOT EXISTS orders_daily_stats (
    event_date STRING,
    school_id BIGINT,
    course_id BIGINT,
    total_orders BIGINT,
    total_revenue DECIMAL(10,2),
    PRIMARY KEY (event_date, school_id, course_id) NOT ENFORCED
) WITH (
    'merge-engine' = 'aggregation',
    'fields.total_orders.aggregate-function' = 'sum',
    'fields.total_revenue.aggregate-function' = 'sum',
    'deletion-vectors.enabled' = 'true',
    'changelog-producer' = 'none',
    'bucket' = '2'
);

-- L2 Table: Watch time aggregation
CREATE TABLE IF NOT EXISTS watchtime_daily_stats (
    event_date STRING,
    school_id BIGINT,
    course_id BIGINT,
    total_watch_seconds BIGINT,
    total_sessions BIGINT,
    PRIMARY KEY (event_date, school_id, course_id) NOT ENFORCED
) WITH (
    'merge-engine' = 'aggregation',
    'fields.total_watch_seconds.aggregate-function' = 'sum',
    'fields.total_sessions.aggregate-function' = 'sum',
    'deletion-vectors.enabled' = 'true',
    'changelog-producer' = 'none',
    'bucket' = '2'
);

SHOW TABLES;
