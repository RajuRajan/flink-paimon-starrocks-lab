-- ============================================
-- V3 LOCAL TEST: Combined init script
-- Creates catalog + all L1 + L2 Paimon tables in one session
-- ============================================

-- Paimon catalog
CREATE CATALOG lakehouse WITH (
    'type' = 'paimon',
    'warehouse' = 'file:///opt/flink/paimon-warehouse'
);
USE CATALOG lakehouse;
CREATE DATABASE IF NOT EXISTS analytics;
USE analytics;

-- ============================================
-- L1 TABLES (8 tables — mirrors V006)
-- ============================================

-- 1. l1_active_users_count — aggregation (SUM n_count)
CREATE TABLE IF NOT EXISTS l1_active_users_count (
  d_eventdate DATE,
  n_school_id BIGINT,
  n_user_type INT,
  n_user_id BIGINT,
  n_count INT,
  PRIMARY KEY (n_school_id, d_eventdate, n_user_type, n_user_id) NOT ENFORCED
) PARTITIONED BY (d_eventdate) WITH (
  'merge-engine' = 'aggregation',
  'fields.n_count.aggregate-function' = 'sum',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

-- 2. l1_user_auth_logs — aggregation (SUM n_count)
CREATE TABLE IF NOT EXISTS l1_user_auth_logs (
  d_eventdate DATE,
  n_school_id BIGINT,
  n_user_type INT,
  n_user_id BIGINT,
  n_auth_type INT,
  n_device_type INT,
  s_device_id STRING,
  s_country_code STRING,
  s_country_region_code STRING,
  s_city STRING,
  s_ip_address STRING,
  n_count INT,
  PRIMARY KEY (n_school_id, d_eventdate, n_user_type, n_user_id, n_auth_type, n_device_type, s_device_id) NOT ENFORCED
) PARTITIONED BY (d_eventdate) WITH (
  'merge-engine' = 'aggregation',
  'fields.n_count.aggregate-function' = 'sum',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

-- 3. l1_user_device_locations — aggregation (SUM n_count)
CREATE TABLE IF NOT EXISTS l1_user_device_locations (
  d_eventdate DATE,
  n_school_id BIGINT,
  n_user_id BIGINT,
  s_country_code STRING,
  s_country_region_code STRING,
  n_count INT,
  PRIMARY KEY (d_eventdate, n_school_id, n_user_id, s_country_code, s_country_region_code) NOT ENFORCED
) PARTITIONED BY (d_eventdate) WITH (
  'merge-engine' = 'aggregation',
  'fields.n_count.aggregate-function' = 'sum',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

-- 4. l1_user_access — deduplicate (last-write-wins)
CREATE TABLE IF NOT EXISTS l1_user_access (
  d_event_date DATE,
  n_school_id BIGINT,
  n_student_id BIGINT,
  n_access_type INT,
  dt_event_reported_utc_time TIMESTAMP(3),
  PRIMARY KEY (n_school_id, d_event_date, n_student_id) NOT ENFORCED
) PARTITIONED BY (d_event_date) WITH (
  'merge-engine' = 'deduplicate',
  'sequence.field' = 'dt_event_reported_utc_time',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

-- 5. l1_page_view_stats — aggregation (SUM n_views)
CREATE TABLE IF NOT EXISTS l1_page_view_stats (
  d_eventdate DATE,
  n_school_id BIGINT,
  n_page_type TINYINT,
  n_screen_id INT,
  s_screen_name STRING,
  n_views INT,
  PRIMARY KEY (d_eventdate, n_school_id, n_page_type, n_screen_id, s_screen_name) NOT ENFORCED
) PARTITIONED BY (d_eventdate) WITH (
  'merge-engine' = 'aggregation',
  'fields.n_views.aggregate-function' = 'sum',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

-- 6. l1_device_dau — L1-dedup (unique student/device/day)
CREATE TABLE IF NOT EXISTS l1_device_dau (
  d_eventdate DATE,
  n_school_id BIGINT,
  n_device_type INT,
  n_student_id BIGINT,
  dt_event_reported_utc_time TIMESTAMP(3),
  PRIMARY KEY (n_school_id, d_eventdate, n_device_type, n_student_id) NOT ENFORCED
) PARTITIONED BY (d_eventdate) WITH (
  'merge-engine' = 'deduplicate',
  'sequence.field' = 'dt_event_reported_utc_time',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

-- 7. l1_device_mau — L1-dedup (unique student/device/month)
CREATE TABLE IF NOT EXISTS l1_device_mau (
  s_event_month STRING,
  n_school_id BIGINT,
  n_device_type INT,
  n_student_id BIGINT,
  dt_event_reported_utc_time TIMESTAMP(3),
  PRIMARY KEY (n_school_id, s_event_month, n_device_type, n_student_id) NOT ENFORCED
) PARTITIONED BY (s_event_month) WITH (
  'merge-engine' = 'deduplicate',
  'sequence.field' = 'dt_event_reported_utc_time',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

-- 8. l1_region_dau — L1-dedup (unique student/region/day)
CREATE TABLE IF NOT EXISTS l1_region_dau (
  d_eventdate DATE,
  n_school_id BIGINT,
  s_city STRING,
  s_country_region_code STRING,
  s_country_code STRING,
  n_student_id BIGINT,
  dt_event_reported_utc_time TIMESTAMP(3),
  PRIMARY KEY (n_school_id, d_eventdate, s_city, s_country_region_code, s_country_code, n_student_id) NOT ENFORCED
) PARTITIONED BY (d_eventdate) WITH (
  'merge-engine' = 'deduplicate',
  'sequence.field' = 'dt_event_reported_utc_time',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

-- ============================================
-- L2 TABLES (3 tables — mirrors V008)
-- ============================================

-- l2_device_dau — daily COUNT DISTINCT devices
CREATE TABLE IF NOT EXISTS l2_device_dau (
  d_eventdate DATE,
  n_school_id BIGINT,
  n_device_type INT,
  n_count BIGINT,
  PRIMARY KEY (n_school_id, d_eventdate, n_device_type) NOT ENFORCED
) PARTITIONED BY (d_eventdate) WITH (
  'merge-engine' = 'aggregation',
  'fields.n_count.aggregate-function' = 'sum',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

-- l2_device_mau — monthly COUNT DISTINCT devices
CREATE TABLE IF NOT EXISTS l2_device_mau (
  s_event_month STRING,
  n_school_id BIGINT,
  n_device_type INT,
  n_count BIGINT,
  PRIMARY KEY (n_school_id, s_event_month, n_device_type) NOT ENFORCED
) PARTITIONED BY (s_event_month) WITH (
  'merge-engine' = 'aggregation',
  'fields.n_count.aggregate-function' = 'sum',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

-- l2_region_dau — daily COUNT DISTINCT users per region
CREATE TABLE IF NOT EXISTS l2_region_dau (
  d_eventdate DATE,
  n_school_id BIGINT,
  s_city STRING,
  s_country_region_code STRING,
  s_country_code STRING,
  n_count BIGINT,
  PRIMARY KEY (n_school_id, d_eventdate, s_city, s_country_region_code, s_country_code) NOT ENFORCED
) PARTITIONED BY (d_eventdate) WITH (
  'merge-engine' = 'aggregation',
  'fields.n_count.aggregate-function' = 'sum',
  'changelog-producer' = 'lookup',
  'sink.use-managed-memory-allocator' = 'true',
  'compaction.optimization-interval' = '12h',
  'write-buffer-spillable' = 'true',
  'sort-spill-threshold' = '3',
  'bucket' = '2'
);

SHOW TABLES;
