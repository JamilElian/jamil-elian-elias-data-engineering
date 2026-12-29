#!/bin/bash
export PROJECT_ID=$(gcloud config get-value project)
export BUCKET_NAME="${PROJECT_ID}-bucket"
export REGION="europe-west1"

# 1. Create BigQuery dataset and time-partitioned realtime table
bq --location=${REGION} mk taxirides

bq --location=${REGION} mk \
  --time_partitioning_field timestamp \
  --schema ride_id:string,point_idx:integer,latitude:float,longitude:float,timestamp:timestamp,meter_reading:float,meter_increment:float,ride_status:string,passenger_count:integer \
  -t taxirides.realtime

# 2. Copy required lab artifacts to Cloud Storage
gcloud storage cp gs://cloud-training/bdml/taxisrcdata/schema.json gs://${BUCKET_NAME}/tmp/schema.json
gcloud storage cp gs://cloud-training/bdml/taxisrcdata/transform.js gs://${BUCKET_NAME}/tmp/transform.js
gcloud storage cp gs://cloud-training/bdml/taxisrcdata/rt_taxidata.csv gs://${BUCKET_NAME}/tmp/rt_taxidata.csv

# 3. Restart Dataflow API connection
gcloud services disable dataflow.googleapis.com
gcloud services enable dataflow.googleapis.com