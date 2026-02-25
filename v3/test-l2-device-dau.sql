-- Test L2: read l1_device_dau → l2_device_dau (batch mode for testing)
CREATE CATALOG lakehouse WITH (
    'type' = 'paimon',
    'warehouse' = 'file:///opt/flink/paimon-warehouse'
);
USE CATALOG lakehouse;
USE analytics;

SET 'execution.runtime-mode' = 'batch';

-- L2 device DAU — COUNT DISTINCT via sum of 1s
INSERT INTO l2_device_dau
SELECT
    d_eventdate,
    n_school_id,
    n_device_type,
    CAST(1 AS BIGINT) AS n_count
FROM l1_device_dau;
