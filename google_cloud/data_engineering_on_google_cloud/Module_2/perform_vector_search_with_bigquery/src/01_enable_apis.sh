PROJECT_ID="qwiklabs-gcp-04-2ddd5ea93e15"

gcloud services enable \
  bigquery.googleapis.com \
  bigqueryconnection.googleapis.com \
  aiplatform.googleapis.com \
  --project="${PROJECT_ID}"
