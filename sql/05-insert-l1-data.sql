-- ============================================
-- STEP 5: Insert Data into L1 Tables
-- ============================================
-- Streaming insert from datagen to Paimon L1 tables
-- Zero Flink state - Paimon handles deduplication

-- Insert into base events (run as streaming job)
INSERT INTO paimon_catalog.analytics.events_base
SELECT
    event_id,
    event_name,
    school_id,
    user_id,
    event_timestamp,
    DATE_FORMAT(event_timestamp, 'yyyy-MM-dd') AS event_date,
    CONCAT('{"amount":', CAST(amount AS STRING), ',"course_id":', CAST(course_id AS STRING), '}') AS payload
FROM default_catalog.default_database.event_source;

-- Insert into active devices dedup (run as streaming job)
INSERT INTO paimon_catalog.analytics.active_devices_dedup
SELECT
    DATE_FORMAT(event_timestamp, 'yyyy-MM-dd') AS event_date,
    school_id,
    device_id,
    event_timestamp AS last_seen_at
FROM default_catalog.default_database.event_source;

-- Insert into active users dedup (run as streaming job)
INSERT INTO paimon_catalog.analytics.active_users_dedup
SELECT
    DATE_FORMAT(event_timestamp, 'yyyy-MM-dd') AS event_date,
    school_id,
    user_id,
    event_timestamp AS last_seen_at
FROM default_catalog.default_database.event_source;
