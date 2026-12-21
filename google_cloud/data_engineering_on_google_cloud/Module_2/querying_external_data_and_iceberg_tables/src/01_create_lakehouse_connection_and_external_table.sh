PROJECT_ID="qwiklabs-gcp-04-196420d89a05"
LOCATION="europe-west1"
CONNECTION_ID="gcs-bucket-qwiklabs-gcp-04-196420d89a05_eds"
DATASET_ID="cymbal_lake"
TABLE_ID="web_log"
GCS_URI="gs://cloud-training/OCBL462/cymbal_synthetic_weblog_data.csv"

# 1. Create Cloud Resource connection in BigQuery
bq mk --connection \
  --connection_type=CLOUD_RESOURCE \
  --location="${LOCATION}" \
  --project_id="${PROJECT_ID}" \
  "${CONNECTION_ID}"

# 2. Retrieve the generated connection service account ID
CONNECTION_SA=$(bq show --connection --location="${LOCATION}" --project_id="${PROJECT_ID}" "${CONNECTION_ID}" --format=json | grep -oE 'bqcx-[^"]+@gcp-sa-bigquery-condel\.iam\.gserviceaccount\.com')
echo "Connection Service Account: ${CONNECTION_SA}"

# 3. Create external table definition over CSV in Cloud Storage
bq mkdef \
  --source_format=CSV \
  --autodetect \
  --connection_id="${PROJECT_ID}.${LOCATION}.${CONNECTION_ID}" \
  "${GCS_URI}" > /tmp/web_log_def.json

bq mk --table \
  --project_id="${PROJECT_ID}" \
  --external_table_definition=/tmp/web_log_def.json \
  "${DATASET_ID}.${TABLE_ID}"
