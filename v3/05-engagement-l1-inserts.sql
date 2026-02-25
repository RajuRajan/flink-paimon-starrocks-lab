-- ============================================
-- V3 LOCAL TEST: Step 5 — L1 INSERT statements
-- Mirrors the SQL from events-engagement-l1.yaml (production job)
--
-- NOTE: Run these one at a time in Flink SQL client.
-- Each INSERT runs as a streaming job — let it run ~30-60 seconds then Ctrl+C.
-- Or run all at once as a StatementSet if you prefer.
--
-- Differences from production:
-- - Source is datagen (flat columns) instead of parsed_events (MAP properties)
-- - No TRY_CAST needed (datagen produces typed values directly)
-- - No IS NOT NULL guards needed (datagen never produces nulls for these)
-- ============================================

USE CATALOG lakehouse;
USE analytics;

-- ============================================
-- Run these as individual streaming jobs.
-- Let each run ~30-60 seconds then Ctrl+C.
-- ============================================

-- 1. l1_active_users_count — active, login, signup events
-- In production: WHERE s_event_name IN ('active', 'login', 'signup')
-- In local: datagen doesn't produce real event names, so we take all rows
INSERT INTO l1_active_users_count
SELECT
    CAST(dt_event_reported_utc_time AS DATE) AS d_eventdate,
    n_school_id,
    n_user_type,
    n_user_id,
    CAST(1 AS INT) AS n_count
FROM default_catalog.default_database.parsed_events;

-- 2. l1_user_auth_logs — login (auth=1), signup (auth=2)
-- INSERT INTO l1_user_auth_logs
-- SELECT
--     CAST(dt_event_reported_utc_time AS DATE) AS d_eventdate,
--     n_school_id,
--     n_user_type,
--     n_user_id,
--     CAST(1 AS INT) AS n_auth_type,
--     n_app_type AS n_device_type,
--     s_device_id,
--     s_country_code,
--     s_country_region_code,
--     s_city,
--     s_ip_address,
--     CAST(1 AS INT) AS n_count
-- FROM default_catalog.default_database.parsed_events;

-- 3. l1_user_device_locations — active, login events
-- INSERT INTO l1_user_device_locations
-- SELECT
--     CAST(dt_event_reported_utc_time AS DATE) AS d_eventdate,
--     n_school_id,
--     n_user_id,
--     s_country_code,
--     s_country_region_code,
--     CAST(1 AS INT) AS n_count
-- FROM default_catalog.default_database.parsed_events;

-- 4. l1_user_access — active events (deduplicate, last-write-wins)
-- INSERT INTO l1_user_access
-- SELECT
--     CAST(dt_event_reported_utc_time AS DATE) AS d_event_date,
--     n_school_id,
--     n_user_id AS n_student_id,
--     n_access_type,
--     dt_event_reported_utc_time
-- FROM default_catalog.default_database.parsed_events;

-- 5. l1_page_view_stats — page_visit events
-- INSERT INTO l1_page_view_stats
-- SELECT
--     CAST(dt_event_local_time AS DATE) AS d_eventdate,
--     n_school_id,
--     n_page_type,
--     n_screen_id,
--     s_screen_name,
--     CAST(1 AS INT) AS n_views
-- FROM default_catalog.default_database.parsed_events;

-- 6. l1_device_dau — active, login (L1-dedup for COUNT DISTINCT)
-- INSERT INTO l1_device_dau
-- SELECT
--     CAST(dt_event_reported_utc_time AS DATE) AS d_eventdate,
--     n_school_id,
--     n_app_type AS n_device_type,
--     n_user_id AS n_student_id,
--     dt_event_reported_utc_time
-- FROM default_catalog.default_database.parsed_events;

-- 7. l1_device_mau — active, login (monthly L1-dedup)
-- INSERT INTO l1_device_mau
-- SELECT
--     DATE_FORMAT(dt_event_reported_utc_time, 'yyyy-MM') AS s_event_month,
--     n_school_id,
--     n_app_type AS n_device_type,
--     n_user_id AS n_student_id,
--     dt_event_reported_utc_time
-- FROM default_catalog.default_database.parsed_events;

-- 8. l1_region_dau — active, login (region L1-dedup)
-- INSERT INTO l1_region_dau
-- SELECT
--     CAST(dt_event_reported_utc_time AS DATE) AS d_eventdate,
--     n_school_id,
--     s_city,
--     s_country_region_code,
--     s_country_code,
--     n_user_id AS n_student_id,
--     dt_event_reported_utc_time
-- FROM default_catalog.default_database.parsed_events;
