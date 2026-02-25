-- Test L1 insert: datagen → l1_active_users_count
-- Run via: docker exec flink-jobmanager ./bin/sql-client.sh -f /opt/flink/v3/test-l1-insert.sql

CREATE CATALOG lakehouse WITH (
    'type' = 'paimon',
    'warehouse' = 'file:///opt/flink/paimon-warehouse'
);

-- Datagen source (simulates parsed_events)
CREATE TEMPORARY TABLE test_events (
    n_school_id BIGINT,
    n_user_id BIGINT,
    n_user_type INT,
    n_app_type INT,
    ts AS CURRENT_TIMESTAMP
) WITH (
    'connector' = 'datagen',
    'rows-per-second' = '100',
    'number-of-rows' = '1000',
    'fields.n_school_id.min' = '1',
    'fields.n_school_id.max' = '5',
    'fields.n_user_id.min' = '1',
    'fields.n_user_id.max' = '50',
    'fields.n_user_type.min' = '0',
    'fields.n_user_type.max' = '1',
    'fields.n_app_type.min' = '1',
    'fields.n_app_type.max' = '3'
);

-- L1 insert (bounded — stops after 1000 rows)
INSERT INTO lakehouse.analytics.l1_active_users_count
SELECT
    CAST(ts AS DATE) AS d_eventdate,
    n_school_id,
    n_user_type,
    n_user_id,
    CAST(1 AS INT) AS n_count
FROM test_events;
