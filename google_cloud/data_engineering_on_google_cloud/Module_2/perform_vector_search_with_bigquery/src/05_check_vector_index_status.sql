SELECT
  table_name,
  index_name,
  index_status,
  coverage_percentage,
  last_refresh_time,
  disable_reason
FROM `qwiklabs-gcp-04-2ddd5ea93e15.bqml_lab.INFORMATION_SCHEMA.VECTOR_INDEXES`;
