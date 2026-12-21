WITH log AS (
  SELECT customer_id, log_id, timestamp, url
  FROM EXTERNAL_QUERY(
    "qwiklabs-gcp-00-a4adc272b438.us-east4.AlloyDB-weblog",
    "SELECT customer_id, CAST(log_id AS VARCHAR(200)) AS log_id, timestamp, url FROM web_log LIMIT 100"
  )
)
SELECT
  log.customer_id,
  log.timestamp,
  log.url,
  C.*
FROM customers.customer_details AS C
INNER JOIN log
  ON C.id = log.customer_id
ORDER BY C.id
LIMIT 100;
