PROJECT_ID="qwiklabs-gcp-00-a4adc272b438"
LOCATION="us-east4"
CONNECTION_ID="AlloyDB-weblog"
ALLOYDB_INSTANCE="//alloydb.googleapis.com/projects/${PROJECT_ID}/locations/${LOCATION}/clusters/cymbal-cluster/instances/cymbal-instance"

gcloud services enable bigqueryconnection.googleapis.com --project="${PROJECT_ID}"

bq mk --connection \
  --connection_type=CLOUD_RESOURCE \
  --location="${LOCATION}" \
  --project_id="${PROJECT_ID}" \
  "${CONNECTION_ID}"

echo "Configure AlloyDB details (${ALLOYDB_INSTANCE}) and postgres credentials in BigQuery Studio or update via bq."
