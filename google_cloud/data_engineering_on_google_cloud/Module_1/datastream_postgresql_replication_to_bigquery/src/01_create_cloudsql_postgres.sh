gcloud services enable sqladmin.googleapis.com

POSTGRES_INSTANCE=postgres-db
DATASTREAM_IPS=34.74.216.163,34.75.166.194,104.196.6.24,34.73.50.6,35.237.45.20

gcloud sql instances create "${POSTGRES_INSTANCE}" \
  --database-version=POSTGRES_14 \
  --cpu=2 \
  --memory=10GB \
  --authorized-networks="${DATASTREAM_IPS}" \
  --region=us-east1 \
  --root-password=pwd \
  --database-flags=cloudsql.logical_decoding=on

gcloud sql instances describe "${POSTGRES_INSTANCE}" \
  --format="value(ipAddresses.ipAddress)"
