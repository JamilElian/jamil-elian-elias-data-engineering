-- 1. Query the Iceberg table stored in Cloud Storage
SELECT *
FROM cymbal_lake.iceberg_web_log
LIMIT 1000;

-- 2. Join the Iceberg table with native BigQuery customer details
SELECT *
FROM cymbal_lake.iceberg_web_log AS WL
INNER JOIN customers.customer_details AS CD
  ON WL.customer_id = CD.id
LIMIT 1000;
