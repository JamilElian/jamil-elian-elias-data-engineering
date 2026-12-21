SELECT *
FROM EXTERNAL_QUERY(
  "qwiklabs-gcp-00-a4adc272b438.us-east4.AlloyDB-weblog",
  "SELECT customer_id, CAST(log_id AS VARCHAR(200)) AS log_id, timestamp, url FROM web_log LIMIT 100"
);
