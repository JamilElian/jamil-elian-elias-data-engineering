#!/bin/bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"

# 1. Enable Private Google Access on the default subnet for serverless Spark executors
gcloud compute networks subnets update default \
    --region=${REGION} \
    --enable-private-ip-google-access

# 2. Create primary staging bucket and temporary BigQuery connector bucket
gcloud storage buckets create gs://${PROJECT_ID} \
    --project=${PROJECT_ID} \
    --location=${REGION}

gcloud storage buckets create gs://${PROJECT_ID}-bqtemp \
    --project=${PROJECT_ID} \
    --location=${REGION}

# 3. Create target BigQuery dataset
bq mk -d loadavro