-- ============================================
-- STEP 8: StarRocks External Catalog Setup
-- ============================================
-- Connect to StarRocks: mysql -h localhost -P 9030 -u root
-- This creates an external catalog pointing to Paimon warehouse

-- Create Paimon external catalog
CREATE EXTERNAL CATALOG paimon_lakehouse PROPERTIES (
    "type" = "paimon",
    "paimon.catalog.type" = "filesystem",
    "paimon.catalog.warehouse" = "file:///opt/paimon-warehouse"
);

-- Use the catalog
SET CATALOG paimon_lakehouse;

-- List databases
SHOW DATABASES;

-- Use analytics database
USE analytics;

-- Show tables
SHOW TABLES;

-- Query L1: Unique devices (COUNT DISTINCT via dedup table)
SELECT
    event_date,
    school_id,
    COUNT(*) AS unique_devices
FROM active_devices_dedup
GROUP BY event_date, school_id
ORDER BY event_date DESC, unique_devices DESC
LIMIT 20;

-- Query L2: Orders with calculated avg
SELECT
    event_date,
    school_id,
    course_id,
    total_orders,
    total_revenue,
    ROUND(total_revenue / total_orders, 2) AS avg_order_value
FROM orders_daily_stats
ORDER BY event_date DESC, total_revenue DESC
LIMIT 20;

-- Create a StarRocks view for dashboard
CREATE VIEW IF NOT EXISTS vw_daily_summary AS
SELECT
    o.event_date,
    o.school_id,
    SUM(o.total_orders) AS total_orders,
    SUM(o.total_revenue) AS total_revenue,
    ROUND(SUM(o.total_revenue) / SUM(o.total_orders), 2) AS avg_order_value
FROM orders_daily_stats o
GROUP BY o.event_date, o.school_id;
