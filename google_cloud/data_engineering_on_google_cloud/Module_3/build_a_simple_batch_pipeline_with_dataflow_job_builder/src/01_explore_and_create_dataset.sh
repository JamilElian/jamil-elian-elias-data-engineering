PROJECT_ID="qwiklabs-gcp-04-4d0c68047f02"
REGION="us-west4"
INPUT_BUCKET="gs://${PROJECT_ID}-input-bucket"

# Preview CSV header and first 5 rows
gcloud storage cat "${INPUT_BUCKET}/source/loan_applications.csv" | head -n 6

# Create destination BigQuery dataset in the lab region
bq --location="${REGION}" mk --dataset \
  "${PROJECT_ID}:loan_data"
