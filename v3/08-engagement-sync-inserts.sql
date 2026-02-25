-- ============================================
-- V3 LOCAL TEST: Step 8 — Sync Paimon → StarRocks
-- Mirrors events-engagement-sync.yaml (production job)
--
-- Creates StarRocks sink temp tables in Flink and syncs data.
-- Run in Flink SQL client AFTER StarRocks tables exist (step 7).
--
-- NOTE: Run one INSERT at a time. Each runs as a streaming job.
-- Let it run ~30-60 seconds then Ctrl+C.
-- ============================================

USE CATALOG lakehouse;
USE analytics;

-- StarRocks sink: l1_active_users_count
CREATE TEMPORARY TABLE sr_l1_active_users_count (
    d_eventdate DATE,
    n_school_id BIGINT,
    n_user_type INT,
    n_user_id BIGINT,
    n_count INT,
    PRIMARY KEY (n_school_id, d_eventdate, n_user_type, n_user_id) NOT ENFORCED
) WITH (
    'connector' = 'starrocks',
    'jdbc-url' = 'jdbc:mysql://starrocks-fe:9030',
    'load-url' = 'starrocks-fe:8030',
    'database-name' = 'analytics',
    'table-name' = 'l1_active_users_count',
    'username' = 'root',
    'password' = '',
    'sink.semantic' = 'at-least-once',
    'sink.buffer-flush.interval-ms' = '15000',
    'sink.properties.format' = 'json',
    'sink.properties.strip_outer_array' = 'true'
);

-- StarRocks sink: l2_device_dau
CREATE TEMPORARY TABLE sr_l2_device_dau (
    d_eventdate DATE,
    n_school_id BIGINT,
    n_device_type INT,
    n_count BIGINT,
    PRIMARY KEY (n_school_id, d_eventdate, n_device_type) NOT ENFORCED
) WITH (
    'connector' = 'starrocks',
    'jdbc-url' = 'jdbc:mysql://starrocks-fe:9030',
    'load-url' = 'starrocks-fe:8030',
    'database-name' = 'analytics',
    'table-name' = 'l2_device_dau',
    'username' = 'root',
    'password' = '',
    'sink.semantic' = 'at-least-once',
    'sink.buffer-flush.interval-ms' = '15000',
    'sink.properties.format' = 'json',
    'sink.properties.strip_outer_array' = 'true'
);

-- Sync L1 → StarRocks
INSERT INTO sr_l1_active_users_count
SELECT * FROM l1_active_users_count /*+ OPTIONS('scan.mode'='latest-full') */;

-- Sync L2 → StarRocks (uncomment after L2 has data)
-- INSERT INTO sr_l2_device_dau
-- SELECT * FROM l2_device_dau /*+ OPTIONS('scan.mode'='latest-full') */;
