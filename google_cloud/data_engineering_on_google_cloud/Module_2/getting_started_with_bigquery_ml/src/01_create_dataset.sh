PROJECT_ID="qwiklabs-gcp-03-7fc8c32a7144"
DATASET_ID="bqml_lab"

bq --location=US mk --dataset "${PROJECT_ID}:${DATASET_ID}"
