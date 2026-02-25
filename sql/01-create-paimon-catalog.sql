-- ============================================
-- STEP 1: Create Paimon Catalog
-- ============================================
-- This creates a filesystem-based Paimon catalog
-- In production, this would point to GCS

CREATE CATALOG paimon_catalog WITH (
    'type' = 'paimon',
    'warehouse' = 'file:///opt/flink/paimon-warehouse'
);

USE CATALOG paimon_catalog;

-- Create analytics database
CREATE DATABASE IF NOT EXISTS analytics;
USE analytics;

-- Verify setup
SHOW DATABASES;
