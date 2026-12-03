#!/bin/bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION=us-east4
export PROJECT_NUMBER=$(gcloud projects describe$PROJECT_ID --format='value(projectNumber)')

# 1. Configure region and platform defaults and enable required APIs
gcloud config set compute/region $REGION
gcloud config set run/region $REGION
gcloud config set run/platform managed
gcloud config set eventarc/location $REGION

gcloud services enable \
  artifactregistry.googleapis.com \
  cloudfunctions.googleapis.com \
  cloudbuild.googleapis.com \
  eventarc.googleapis.com \
  run.googleapis.com \
  logging.googleapis.com \
  pubsub.googleapis.com

# 2. Grant Eventarc and Pub/Sub permissions
gcloud projects add-iam-policy-binding $PROJECT_ID \
    --member="serviceAccount:$PROJECT_NUMBER-compute@developer.gserviceaccount.com" \
    --role="roles/eventarc.eventReceiver" \
    --condition=None

gcloud beta services identity create --service=storage.googleapis.com --project=$PROJECT_ID

gcloud projects add-iam-policy-binding $PROJECT_ID \
    --member="serviceAccount:service-$PROJECT_NUMBER@gs-project-accounts.iam.gserviceaccount.com" \
    --role='roles/pubsub.publisher' \
    --condition=None

# 3. Create staging GCS bucket and BigQuery dataset
gcloud storage buckets create gs://$PROJECT_ID --location=$REGION
bq mk -d loadavro

# 4. Install dependencies and deploy Cloud Run function
npm install @google-cloud/storage @google-cloud/bigquery

gcloud functions deploy loadBigQueryFromAvro \
    --gen2 \
    --runtime nodejs26 \
    --source . \
    --region $REGION \
    --trigger-resource gs://$PROJECT_ID \
    --trigger-event google.storage.object.finalize \
    --memory=512Mi \
    --timeout=540s \
    --service-account=$PROJECT_NUMBER-compute@developer.gserviceaccount.com \
    --quiet

# 5. Verify trigger and upload sample Avro file to trigger load
gcloud eventarc triggers list --location=$REGION
wget https://storage.googleapis.com/cloud-training/dataengineering/lab_assets/idegc/campaigns.avro
gcloud storage cp campaigns.avro gs://$PROJECT_ID