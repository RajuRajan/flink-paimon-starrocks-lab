# V3 Local Test — events-engagement domain

Tests the production engagement pipeline locally using datagen instead of PubSub.

## Quick Start

### 1. Start Flink (rebuild to pick up new Dockerfile)
```bash
cd ~/Documents/flink-paimon-starrocks-lab
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

### 2. Start StarRocks
```bash
docker-compose -f docker-compose-starrocks.yml up -d

# Wait ~30s for FE to start, then add BE node (one-time):
mysql -h 127.0.0.1 -P 9030 -u root -e "ALTER SYSTEM ADD BACKEND 'starrocks-be:9050';"
```

### 3. Create StarRocks tables
```bash
mysql -h 127.0.0.1 -P 9030 -u root < v3/07-starrocks-setup.sql
```

### 4. Open Flink SQL client and run steps
```bash
docker exec -it flink-jobmanager ./bin/sql-client.sh
```

Run in order inside Flink SQL client:
```
-- Step 1: Create catalogs
!source /opt/flink/v3/01-setup-catalogs.sql

-- Step 2: Create L1 Paimon tables
!source /opt/flink/v3/02-engagement-l1-tables.sql

-- Step 3: Create L2 Paimon tables
!source /opt/flink/v3/03-engagement-l2-tables.sql

-- Step 4: Create datagen source
!source /opt/flink/v3/04-datagen-engagement-events.sql

-- Step 5: Run L1 inserts (one at a time, Ctrl+C after ~60s)
-- Uncomment and run individual INSERTs from:
!source /opt/flink/v3/05-engagement-l1-inserts.sql

-- Step 6: Run L2 inserts (after L1 has data)
!source /opt/flink/v3/06-engagement-l2-inserts.sql

-- Step 7: (already done in step 3 via mysql client)

-- Step 8: Sync to StarRocks
!source /opt/flink/v3/08-engagement-sync-inserts.sql

-- Step 9: Verify data
!source /opt/flink/v3/09-query-verify.sql
```

### 5. Verify in StarRocks
```bash
mysql -h 127.0.0.1 -P 9030 -u root -e "
  USE analytics;
  SELECT d_eventdate, n_school_id, SUM(n_count) AS total
  FROM l1_active_users_count
  GROUP BY d_eventdate, n_school_id
  ORDER BY d_eventdate LIMIT 10;
"
```

## What This Tests

| Layer | What's Tested | What's NOT Tested |
|-------|--------------|-------------------|
| **Paimon DDL** | Table creation, merge engines, partitions, PK | GCS storage (uses local filesystem) |
| **L1 SQL** | INSERT logic, column types, aggregation | PubSub source, JSON parsing, validation |
| **L2 SQL** | Changelog reading, COUNT DISTINCT pattern | Production scan modes |
| **Sync** | StarRocks connector, Stream Load, PK upsert | Production network, credentials |
| **StarRocks DDL** | Table creation, PK, partitions, distribution | Replication (uses replication_num=1) |

## Clean Reset
```bash
docker-compose down
docker-compose -f docker-compose-starrocks.yml down
rm -rf paimon-warehouse/analytics.db starrocks/fe/meta starrocks/be/storage
docker-compose build --no-cache && docker-compose up -d
```

## Files

| File | Purpose |
|------|---------|
| 01-setup-catalogs.sql | Paimon catalog + analytics database |
| 02-engagement-l1-tables.sql | 8 L1 Paimon tables (matches V006 migration) |
| 03-engagement-l2-tables.sql | 3 L2 Paimon tables (matches V008 migration) |
| 04-datagen-engagement-events.sql | Datagen source simulating parsed_events |
| 05-engagement-l1-inserts.sql | L1 INSERT statements (matches production job) |
| 06-engagement-l2-inserts.sql | L2 INSERT statements (matches production job) |
| 07-starrocks-setup.sql | 11 StarRocks native tables (matches V009 migration) |
| 08-engagement-sync-inserts.sql | Paimon → StarRocks sync (matches production job) |
| 09-query-verify.sql | Verification queries (L1 vs L2 comparison) |
