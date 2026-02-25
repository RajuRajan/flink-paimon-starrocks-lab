-- Test sync: Paimon l1_active_users_count → StarRocks (batch mode)
CREATE CATALOG lakehouse WITH (
    'type' = 'paimon',
    'warehouse' = 'file:///opt/flink/paimon-warehouse'
);
USE CATALOG lakehouse;
USE analytics;

SET 'execution.runtime-mode' = 'batch';

-- StarRocks sink
CREATE TEMPORARY TABLE sr_l1_active_users_count (
    d_eventdate DATE,
    n_school_id BIGINT,
    n_user_type INT,
    n_user_id BIGINT,
    n_count INT,
    PRIMARY KEY (n_school_id, d_eventdate, n_user_type, n_user_id) NOT ENFORCED
) WITH (
    'connector' = 'starrocks',
    'jdbc-url' = 'jdbc:mysql://starrocks-fe:9030',
    'load-url' = 'starrocks-fe:8030',
    'database-name' = 'analytics',
    'table-name' = 'l1_active_users_count',
    'username' = 'root',
    'password' = '',
    'sink.semantic' = 'at-least-once',
    'sink.buffer-flush.interval-ms' = '5000',
    'sink.properties.format' = 'json',
    'sink.properties.strip_outer_array' = 'true'
);

-- Batch read from Paimon → StarRocks
INSERT INTO sr_l1_active_users_count
SELECT * FROM l1_active_users_count;
