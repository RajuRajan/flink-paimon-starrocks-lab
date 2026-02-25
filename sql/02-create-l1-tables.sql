-- ============================================
-- STEP 2: Create L1 Tables (Base Events + Dedup)
-- ============================================
-- L1 tables store base events and deduplicated events
-- Using merge-engine = 'deduplicate' for last-write-wins

USE CATALOG paimon_catalog;
USE analytics;

-- L1 Table: Raw events (deduplicated by event_id)
CREATE TABLE IF NOT EXISTS events_base (
    event_id STRING,
    event_name STRING,
    school_id BIGINT,
    user_id BIGINT,
    event_timestamp TIMESTAMP(3),
    event_date STRING,
    payload STRING,
    PRIMARY KEY (event_date, event_id) NOT ENFORCED
) WITH (
    'merge-engine' = 'deduplicate',
    'deletion-vectors.enabled' = 'true',
    'changelog-producer' = 'none',
    'bucket' = '2'
);

-- L1 Table: Active devices (for COUNT DISTINCT)
-- PK includes device_id so COUNT(*) = COUNT DISTINCT device_id
CREATE TABLE IF NOT EXISTS active_devices_dedup (
    event_date STRING,
    school_id BIGINT,
    device_id STRING,
    last_seen_at TIMESTAMP(3),
    PRIMARY KEY (event_date, school_id, device_id) NOT ENFORCED
) WITH (
    'merge-engine' = 'deduplicate',
    'deletion-vectors.enabled' = 'true',
    'changelog-producer' = 'none',
    'bucket' = '2'
);

-- L1 Table: Active users (for COUNT DISTINCT users)
CREATE TABLE IF NOT EXISTS active_users_dedup (
    event_date STRING,
    school_id BIGINT,
    user_id BIGINT,
    last_seen_at TIMESTAMP(3),
    PRIMARY KEY (event_date, school_id, user_id) NOT ENFORCED
) WITH (
    'merge-engine' = 'deduplicate',
    'deletion-vectors.enabled' = 'true',
    'changelog-producer' = 'none',
    'bucket' = '2'
);

SHOW TABLES;
