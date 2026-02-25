-- ============================================
-- V3 LOCAL TEST: Step 1 — Create catalogs and databases
-- Mirrors V001 + V002 production migrations
-- ============================================

-- Paimon lakehouse catalog (local filesystem instead of GCS)
CREATE CATALOG lakehouse WITH (
    'type' = 'paimon',
    'warehouse' = 'file:///opt/flink/paimon-warehouse'
);

USE CATALOG lakehouse;
CREATE DATABASE IF NOT EXISTS analytics;
USE analytics;

-- Verify
SHOW DATABASES;
