-- ============================================
-- STEP 4: Generate Sample Data with Datagen
-- ============================================
-- This creates sample event streams for testing

USE CATALOG default_catalog;
USE default_database;

-- Set result mode for viewing
SET 'sql-client.execution.result-mode' = 'tableau';

-- Create datagen source for events
CREATE TABLE IF NOT EXISTS event_source (
    event_id STRING,
    event_name STRING,
    school_id BIGINT,
    user_id BIGINT,
    device_id STRING,
    course_id BIGINT,
    amount DECIMAL(10,2),
    watch_seconds BIGINT,
    event_timestamp AS CURRENT_TIMESTAMP,
    WATERMARK FOR event_timestamp AS event_timestamp - INTERVAL '5' SECOND
) WITH (
    'connector' = 'datagen',
    'rows-per-second' = '10',
    'fields.event_id.kind' = 'random',
    'fields.event_id.length' = '32',
    'fields.event_name.kind' = 'random',
    'fields.event_name.length' = '3',
    'fields.school_id.kind' = 'random',
    'fields.school_id.min' = '1',
    'fields.school_id.max' = '100',
    'fields.user_id.kind' = 'random',
    'fields.user_id.min' = '1',
    'fields.user_id.max' = '10000',
    'fields.device_id.kind' = 'random',
    'fields.device_id.length' = '16',
    'fields.course_id.kind' = 'random',
    'fields.course_id.min' = '1',
    'fields.course_id.max' = '500',
    'fields.amount.kind' = 'random',
    'fields.amount.min' = '10',
    'fields.amount.max' = '5000',
    'fields.watch_seconds.kind' = 'random',
    'fields.watch_seconds.min' = '10',
    'fields.watch_seconds.max' = '3600'
);

-- Preview the data
SELECT * FROM event_source LIMIT 10;
