-- ============================================
-- V3 LOCAL TEST: Step 3 — Create engagement L2 Paimon tables
-- Mirrors V008__events_engagement_l2.sql (production migration)
-- ============================================

USE CATALOG lakehouse;
USE analytics;

-- l2_device_dau — daily active users per device type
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

-- l2_device_mau — monthly active users per device type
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

-- l2_region_dau — daily active users per region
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
