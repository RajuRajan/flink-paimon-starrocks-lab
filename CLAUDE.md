# Flink + Paimon + StarRocks Lab

## Project Context
Local Docker-based lab for testing analyticsv3 pipeline. Matches production versions:
- **Flink 1.19.1** + **Paimon 1.3.1** + **StarRocks 4.0.3** + **StarRocks connector 1.2.14**

## Key Architecture
- **Zero Flink State**: All dedup/aggregation in Paimon merge-engines, Flink is stateless
- **L1 tables**: `merge-engine = 'deduplicate'` for COUNT DISTINCT patterns
- **L2 tables**: `merge-engine = 'aggregation'` with SUM for counters
- **Sync**: Paimon changelog → StarRocks native tables via Stream Load

## Directory Structure
- `sql/` — Original tutorial scripts (01-08)
- `v3/` — Production v3 migration tests (engagement domain)
- `paimon-warehouse/` — Local Paimon data files
- `starrocks/` — StarRocks FE/BE data

## Quick Commands
```bash
# Start Flink
docker-compose up -d

# Start StarRocks
docker-compose -f docker-compose-starrocks.yml up -d

# Flink SQL client
docker exec -it flink-jobmanager ./bin/sql-client.sh

# StarRocks MySQL client
mysql -h 127.0.0.1 -P 9030 -u root

# Flink Web UI
open http://localhost:8081
```

## Related
- Production codebase: `~/Documents/analyticsv3/`
- v3 test guide: `v3/README.md`
