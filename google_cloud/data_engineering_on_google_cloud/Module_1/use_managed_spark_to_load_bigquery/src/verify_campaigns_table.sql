-- Verify schema inference and loaded Avro records in BigQuery
SELECT
  created_at,
  period,
  campaign_name,
  amount,
  advertising_channel,
  bid_type,
  id
FROM `qwiklabs-gcp-03-64b0bd85593d.loadavro.campaigns`
ORDER BY id;