-- Test L1 insert: datagen → l1_device_dau (for L2 testing)
CREATE CATALOG lakehouse WITH (
    'type' = 'paimon',
    'warehouse' = 'file:///opt/flink/paimon-warehouse'
);

CREATE TEMPORARY TABLE test_device_events (
    n_school_id BIGINT,
    n_device_type INT,
    n_student_id BIGINT,
    ts TIMESTAMP(3)
) WITH (
    'connector' = 'datagen',
    'rows-per-second' = '200',
    'number-of-rows' = '2000',
    'fields.n_school_id.min' = '1',
    'fields.n_school_id.max' = '5',
    'fields.n_device_type.min' = '1',
    'fields.n_device_type.max' = '3',
    'fields.n_student_id.min' = '1',
    'fields.n_student_id.max' = '100'
);

-- L1 device DAU insert (bounded — stops after 2000 rows)
INSERT INTO lakehouse.analytics.l1_device_dau
SELECT
    CAST(ts AS DATE) AS d_eventdate,
    n_school_id,
    n_device_type,
    n_student_id,
    ts AS dt_event_reported_utc_time
FROM test_device_events;
