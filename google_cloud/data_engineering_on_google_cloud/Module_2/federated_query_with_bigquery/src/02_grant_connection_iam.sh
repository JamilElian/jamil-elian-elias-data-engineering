PROJECT_ID="qwiklabs-gcp-00-a4adc272b438"
CONNECTION_SA="service-392934038537@gcp-sa-bigqueryconnection.iam.gserviceaccount.com"

gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${CONNECTION_SA}" \
  --role="roles/alloydb.client" \
  --condition=None

gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${CONNECTION_SA}" \
  --role="roles/bigquery.connectionUser" \
  --condition=None
