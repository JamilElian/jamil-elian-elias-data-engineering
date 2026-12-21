CREATE TABLE cymbal_lake.iceberg_web_log
WITH CONNECTION `projects/qwiklabs-gcp-04-196420d89a05/locations/europe-west1/connections/gcs-bucket-qwiklabs-gcp-04-196420d89a05_eds`
OPTIONS (
  table_format = 'ICEBERG',
  storage_uri = 'gs://gcs-bucket-qwiklabs-gcp-04-196420d89a05'
) AS
SELECT * FROM `cymbal_lake.web_log`;
