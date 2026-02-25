-- ============================================
-- V3 LOCAL TEST: Step 6 — L2 INSERT statements
-- Mirrors the SQL from events-engagement-l2.yaml (production job)
--
-- IMPORTANT: Run these AFTER L1 inserts have run and produced data.
-- L2 reads L1-dedup changelog — needs L1 data + compaction to exist.
--
-- In production: scan.mode='compacted-full'
-- In local: same — reads full compacted snapshot then streams changelog
-- ============================================

USE CATALOG lakehouse;
USE analytics;

-- 1. l2_device_dau — daily COUNT DISTINCT devices
INSERT INTO l2_device_dau
SELECT
    d_eventdate,
    n_school_id,
    n_device_type,
    CAST(1 AS BIGINT) AS n_count
FROM l1_device_dau /*+ OPTIONS('scan.mode'='compacted-full') */;

-- 2. l2_device_mau — monthly COUNT DISTINCT devices
-- INSERT INTO l2_device_mau
-- SELECT
--     s_event_month,
--     n_school_id,
--     n_device_type,
--     CAST(1 AS BIGINT) AS n_count
-- FROM l1_device_mau /*+ OPTIONS('scan.mode'='compacted-full') */;

-- 3. l2_region_dau — daily COUNT DISTINCT users per region
-- INSERT INTO l2_region_dau
-- SELECT
--     d_eventdate,
--     n_school_id,
--     s_city,
--     s_country_region_code,
--     s_country_code,
--     CAST(1 AS BIGINT) AS n_count
-- FROM l1_region_dau /*+ OPTIONS('scan.mode'='compacted-full') */;
