-- ============================================
-- V3 LOCAL TEST: Step 7 — StarRocks native tables
-- Mirrors V009__events_engagement_sync.sql (production migration)
-- Run in StarRocks MySQL client: mysql -h 127.0.0.1 -P 9030 -u root
-- ============================================

-- Add BE node (run once after first StarRocks start)
-- ALTER SYSTEM ADD BACKEND 'starrocks-be:9050';

CREATE DATABASE IF NOT EXISTS analytics;
USE analytics;

-- 1. l1_active_users_count
CREATE TABLE IF NOT EXISTS l1_active_users_count (
  n_school_id BIGINT,
  d_eventdate DATE,
  n_user_type INT,
  n_user_id BIGINT,
  n_count INT
) ENGINE=OLAP
PRIMARY KEY(n_school_id, d_eventdate, n_user_type, n_user_id)
PARTITION BY date_trunc('month', d_eventdate)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "partition_live_number" = "36",
  "compression" = "LZ4"
);

-- 2. l1_user_auth_logs
CREATE TABLE IF NOT EXISTS l1_user_auth_logs (
  n_school_id BIGINT,
  d_eventdate DATE,
  n_user_type INT,
  n_user_id BIGINT,
  n_auth_type INT,
  n_device_type INT,
  s_device_id VARCHAR(512),
  s_country_code VARCHAR(20),
  s_country_region_code VARCHAR(20),
  s_city VARCHAR(255),
  s_ip_address VARCHAR(45),
  n_count INT
) ENGINE=OLAP
PRIMARY KEY(n_school_id, d_eventdate, n_user_type, n_user_id, n_auth_type, n_device_type, s_device_id)
PARTITION BY date_trunc('month', d_eventdate)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "partition_live_number" = "36",
  "compression" = "LZ4"
);

-- 3. l1_user_device_locations
CREATE TABLE IF NOT EXISTS l1_user_device_locations (
  d_eventdate DATE,
  n_school_id BIGINT,
  n_user_id BIGINT,
  s_country_code VARCHAR(20),
  s_country_region_code VARCHAR(20),
  n_count INT
) ENGINE=OLAP
PRIMARY KEY(d_eventdate, n_school_id, n_user_id, s_country_code, s_country_region_code)
PARTITION BY date_trunc('month', d_eventdate)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "partition_live_number" = "36",
  "compression" = "LZ4"
);

-- 4. l1_user_access
CREATE TABLE IF NOT EXISTS l1_user_access (
  n_school_id BIGINT,
  d_event_date DATE,
  n_student_id BIGINT,
  n_access_type INT,
  dt_event_reported_utc_time DATETIME
) ENGINE=OLAP
PRIMARY KEY(n_school_id, d_event_date, n_student_id)
PARTITION BY date_trunc('month', d_event_date)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "partition_live_number" = "36",
  "compression" = "LZ4"
);

-- 5. l1_page_view_stats
CREATE TABLE IF NOT EXISTS l1_page_view_stats (
  d_eventdate DATE,
  n_school_id BIGINT,
  n_page_type TINYINT,
  n_screen_id INT,
  s_screen_name VARCHAR(512),
  n_views INT
) ENGINE=OLAP
PRIMARY KEY(d_eventdate, n_school_id, n_page_type, n_screen_id, s_screen_name)
PARTITION BY date_trunc('month', d_eventdate)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "partition_live_number" = "36",
  "compression" = "LZ4"
);

-- 6. l1_device_dau
CREATE TABLE IF NOT EXISTS l1_device_dau (
  n_school_id BIGINT,
  d_eventdate DATE,
  n_device_type INT,
  n_student_id BIGINT,
  dt_event_reported_utc_time DATETIME
) ENGINE=OLAP
PRIMARY KEY(n_school_id, d_eventdate, n_device_type, n_student_id)
PARTITION BY date_trunc('month', d_eventdate)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "partition_live_number" = "36",
  "compression" = "LZ4"
);

-- 7. l1_device_mau
CREATE TABLE IF NOT EXISTS l1_device_mau (
  n_school_id BIGINT,
  s_event_month VARCHAR(7),
  n_device_type INT,
  n_student_id BIGINT,
  dt_event_reported_utc_time DATETIME
) ENGINE=OLAP
PRIMARY KEY(n_school_id, s_event_month, n_device_type, n_student_id)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "compression" = "LZ4"
);

-- 8. l1_region_dau
CREATE TABLE IF NOT EXISTS l1_region_dau (
  n_school_id BIGINT,
  d_eventdate DATE,
  s_city VARCHAR(255),
  s_country_region_code VARCHAR(20),
  s_country_code VARCHAR(20),
  n_student_id BIGINT,
  dt_event_reported_utc_time DATETIME
) ENGINE=OLAP
PRIMARY KEY(n_school_id, d_eventdate, s_city, s_country_region_code, s_country_code, n_student_id)
PARTITION BY date_trunc('month', d_eventdate)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "partition_live_number" = "36",
  "compression" = "LZ4"
);

-- 9. l2_device_dau
CREATE TABLE IF NOT EXISTS l2_device_dau (
  n_school_id BIGINT,
  d_eventdate DATE,
  n_device_type INT,
  n_count BIGINT
) ENGINE=OLAP
PRIMARY KEY(n_school_id, d_eventdate, n_device_type)
PARTITION BY date_trunc('month', d_eventdate)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "partition_live_number" = "36",
  "compression" = "LZ4"
);

-- 10. l2_device_mau
CREATE TABLE IF NOT EXISTS l2_device_mau (
  n_school_id BIGINT,
  s_event_month VARCHAR(7),
  n_device_type INT,
  n_count BIGINT
) ENGINE=OLAP
PRIMARY KEY(n_school_id, s_event_month, n_device_type)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "compression" = "LZ4"
);

-- 11. l2_region_dau
CREATE TABLE IF NOT EXISTS l2_region_dau (
  n_school_id BIGINT,
  d_eventdate DATE,
  s_city VARCHAR(255),
  s_country_region_code VARCHAR(20),
  s_country_code VARCHAR(20),
  n_count BIGINT
) ENGINE=OLAP
PRIMARY KEY(n_school_id, d_eventdate, s_city, s_country_region_code, s_country_code)
PARTITION BY date_trunc('month', d_eventdate)
DISTRIBUTED BY HASH(n_school_id)
PROPERTIES (
  "replication_num" = "1",
  "partition_live_number" = "36",
  "compression" = "LZ4"
);

SHOW TABLES;
