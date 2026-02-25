# Flink + Paimon + StarRocks Learning Lab

Local environment for learning the analytics pipeline architecture:
- **Flink 1.19** - Stream processing
- **Paimon 1.0** - Lakehouse table format with merge-engines
- **StarRocks 3.2** - Analytics serving layer (optional, separate setup)

## Architecture Overview

```
                    ┌─────────────────────────────────────┐
                    │         DATAGEN (Events)            │
                    └──────────────┬──────────────────────┘
                                   │
                    ┌──────────────▼──────────────────────┐
                    │          APACHE FLINK               │
                    │     (Stateless Processing)          │
                    │                                     │
                    │  ┌─────────┐      ┌─────────────┐   │
                    │  │L1 Tables│      │ L2 Tables   │   │
                    │  │(Dedup)  │      │(Aggregation)│   │
                    │  └────┬────┘      └──────┬──────┘   │
                    └───────┼──────────────────┼──────────┘
                            │                  │
                    ┌───────▼──────────────────▼──────────┐
                    │        PAIMON LAKEHOUSE             │
                    │  (merge-engine handles aggregation) │
                    │  (deletion vectors for fast reads)  │
                    └─────────────────────────────────────┘
```

## Quick Start

### 1. Start Flink + Paimon

```bash
cd /Users/rajarajan/Documents/flink-paimon-starrocks-lab
docker-compose up -d
```

### 2. Access Flink Dashboard

Open: **http://localhost:8081**

### 3. Open Flink SQL Client

```bash
docker exec -it flink-jobmanager ./bin/sql-client.sh
```

### 4. Run the Tutorial

```sql
-- Step 1: Create Paimon catalog
CREATE CATALOG paimon_catalog WITH (
    'type' = 'paimon',
    'warehouse' = 'file:///opt/flink/paimon-warehouse'
);

USE CATALOG paimon_catalog;
CREATE DATABASE IF NOT EXISTS analytics;
USE analytics;

-- Step 2: Create L1 table (dedup for COUNT DISTINCT)
CREATE TABLE IF NOT EXISTS active_devices_dedup (
    event_date STRING,
    school_id BIGINT,
    device_id STRING,
    last_seen_at TIMESTAMP(3),
    PRIMARY KEY (event_date, school_id, device_id) NOT ENFORCED
) WITH (
    'merge-engine' = 'deduplicate',
    'deletion-vectors.enabled' = 'true',
    'bucket' = '2'
);

-- Step 3: Create L2 table (aggregation for SUM/COUNT)
CREATE TABLE IF NOT EXISTS orders_daily_stats (
    event_date STRING,
    school_id BIGINT,
    total_orders BIGINT,
    total_revenue DECIMAL(10,2),
    PRIMARY KEY (event_date, school_id) NOT ENFORCED
) WITH (
    'merge-engine' = 'aggregation',
    'fields.total_orders.aggregate-function' = 'sum',
    'fields.total_revenue.aggregate-function' = 'sum',
    'deletion-vectors.enabled' = 'true',
    'bucket' = '2'
);

-- Step 4: Create datagen source
USE CATALOG default_catalog;
USE default_database;

CREATE TABLE event_source (
    event_id STRING,
    school_id BIGINT,
    device_id STRING,
    amount DECIMAL(10,2),
    event_timestamp AS CURRENT_TIMESTAMP
) WITH (
    'connector' = 'datagen',
    'rows-per-second' = '10',
    'fields.event_id.length' = '32',
    'fields.school_id.min' = '1',
    'fields.school_id.max' = '100',
    'fields.device_id.length' = '16',
    'fields.amount.min' = '10',
    'fields.amount.max' = '5000'
);

-- Preview data
SET 'sql-client.execution.result-mode' = 'tableau';
SELECT * FROM event_source LIMIT 5;

-- Step 5: Insert into L1 (streaming - Ctrl+C to stop)
INSERT INTO paimon_catalog.analytics.active_devices_dedup
SELECT
    DATE_FORMAT(event_timestamp, 'yyyy-MM-dd') AS event_date,
    school_id,
    device_id,
    event_timestamp AS last_seen_at
FROM event_source;

-- Step 6: Insert into L2 (run in another session)
INSERT INTO paimon_catalog.analytics.orders_daily_stats
SELECT
    DATE_FORMAT(event_timestamp, 'yyyy-MM-dd') AS event_date,
    school_id,
    CAST(1 AS BIGINT) AS total_orders,
    amount AS total_revenue
FROM event_source;

-- Step 7: Query results (in batch mode)
SET 'execution.runtime-mode' = 'batch';

-- COUNT DISTINCT devices (COUNT(*) on dedup table)
SELECT
    event_date,
    school_id,
    COUNT(*) AS unique_devices
FROM paimon_catalog.analytics.active_devices_dedup
GROUP BY event_date, school_id
LIMIT 20;

-- Aggregated orders with avg
SELECT
    event_date,
    school_id,
    total_orders,
    total_revenue,
    ROUND(total_revenue / total_orders, 2) AS avg_order
FROM paimon_catalog.analytics.orders_daily_stats
LIMIT 20;
```

## Key Concepts

### L1 Tables (merge-engine = 'deduplicate')
- PK includes the distinct column (device_id)
- `COUNT(*)` = `COUNT DISTINCT device_id`
- Last-write-wins for non-PK fields

### L2 Tables (merge-engine = 'aggregation')
- Flink emits 1 row per event (no state)
- Paimon SUM/COUNT accumulates
- AVG = SUM/COUNT at query time

### Zero Flink State
- All aggregations in Paimon merge-engine
- No Flink windows or state
- Easy checkpoint/recovery

### Deletion Vectors
- Fast reads without compaction wait
- `deletion-vectors.enabled = true`

## SQL Files (Advanced)

Full SQL scripts are in `./sql/` directory:
```bash
# Run all setup
docker exec -it flink-jobmanager cat /opt/flink/sql/01-create-paimon-catalog.sql
```

## Commands

```bash
# Start
docker-compose up -d

# Stop
docker-compose down

# Logs
docker-compose logs -f

# Flink SQL
docker exec -it flink-jobmanager ./bin/sql-client.sh

# List jobs
docker exec -it flink-jobmanager ./bin/flink list

# Cancel job
docker exec -it flink-jobmanager ./bin/flink cancel <job-id>
```

## Add StarRocks (Optional)

After Flink + Paimon works:
```bash
docker-compose -f docker-compose-starrocks.yml up -d

# Connect
mysql -h localhost -P 9030 -u root

# Create external catalog
CREATE EXTERNAL CATALOG paimon_lakehouse PROPERTIES (
    "type" = "paimon",
    "paimon.catalog.type" = "filesystem",
    "paimon.catalog.warehouse" = "file:///opt/paimon-warehouse"
);
```

## Learning Action Items

From your meeting notes:

- [ ] **Paimon docs**: read-only tables, L0/L1/L2, LSM trees
- [ ] **Deletion vectors**: how they enable fast reads
- [ ] **Merge engines**: deduplicate vs aggregation
- [ ] **Zero Flink state**: stateless aggregation pattern
- [ ] **COUNT DISTINCT**: via dedup table pattern
- [ ] **StarRocks caching**: external catalog mechanism

## Directory Structure

```
flink-paimon-starrocks-lab/
├── docker-compose.yml              # Flink only
├── docker-compose-starrocks.yml    # StarRocks (optional)
├── Dockerfile
├── sql/                            # SQL scripts
├── paimon-warehouse/               # Paimon data
└── logs/flink/                     # Flink logs
```
