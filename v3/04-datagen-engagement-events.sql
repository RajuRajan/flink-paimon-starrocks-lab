-- ============================================
-- V3 LOCAL TEST: Step 4 — Create datagen source simulating engagement events
-- Replaces PubSub source for local testing.
-- Generates events matching the parsed_events view shape from production.
-- ============================================

USE CATALOG default_catalog;
USE default_database;

-- Simulates the parsed_events view that the Java EventsToL1Pipeline creates.
-- In production: PubSub JSON → Java parse → registered as parsed_events view.
-- Here: datagen produces rows directly in the same shape.
CREATE TABLE IF NOT EXISTS parsed_events (
    -- Event metadata
    s_event_id STRING,
    s_event_name STRING,
    dt_event_reported_utc_time TIMESTAMP(3),
    dt_event_local_time TIMESTAMP(3),
    event_month STRING,

    -- Property MAPs (simulated with limited values)
    n_school_id BIGINT,
    n_user_id BIGINT,
    n_user_type INT,
    n_access_type INT,
    n_app_type INT,
    s_device_id STRING,
    s_country_code STRING,
    s_country_region_code STRING,
    s_city STRING,
    s_ip_address STRING,
    n_page_type TINYINT,
    n_screen_id INT,
    s_screen_name STRING
) WITH (
    'connector' = 'datagen',
    'rows-per-second' = '10',
    'fields.s_event_id.length' = '16',
    'fields.s_event_name.length' = '6',
    'fields.n_school_id.min' = '1',
    'fields.n_school_id.max' = '5',
    'fields.n_user_id.min' = '1',
    'fields.n_user_id.max' = '50',
    'fields.n_user_type.min' = '0',
    'fields.n_user_type.max' = '1',
    'fields.n_access_type.min' = '1',
    'fields.n_access_type.max' = '4',
    'fields.n_app_type.min' = '1',
    'fields.n_app_type.max' = '3',
    'fields.s_device_id.length' = '8',
    'fields.s_country_code.length' = '2',
    'fields.s_country_region_code.length' = '4',
    'fields.s_city.length' = '6',
    'fields.s_ip_address.length' = '11',
    'fields.n_page_type.min' = '1',
    'fields.n_page_type.max' = '5',
    'fields.n_screen_id.min' = '1',
    'fields.n_screen_id.max' = '20',
    'fields.s_screen_name.length' = '8',
    'fields.event_month.length' = '7'
);

-- Preview
SET 'sql-client.execution.result-mode' = 'tableau';
SELECT * FROM parsed_events LIMIT 5;
