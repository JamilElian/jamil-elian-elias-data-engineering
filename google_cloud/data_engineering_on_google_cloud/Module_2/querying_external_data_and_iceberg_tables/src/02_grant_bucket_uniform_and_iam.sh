PROJECT_ID="qwiklabs-gcp-04-196420d89a05"
BUCKET_NAME="gcs-bucket-${PROJECT_ID}"
CONNECTION_SA="bqcx-265407095710-kszd@gcp-sa-bigquery-condel.iam.gserviceaccount.com"

# 1. Switch bucket access control to Uniform
gcloud storage buckets update "gs://${BUCKET_NAME}" \
  --uniform-bucket-level-access

# 2. Grant Storage Object User role to the BigQuery connection service account
gcloud storage buckets add-iam-policy-binding "gs://${BUCKET_NAME}" \
  --member="serviceAccount:${CONNECTION_SA}" \
  --role="roles/storage.objectUser"
