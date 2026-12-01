#!/bin/bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"

# Download sample Avro file, upload to GCS, and prepare Dataproc templates
wget -q https://storage.googleapis.com/cloud-training/dataengineering/lab_assets/idegc/campaigns.avro
gcloud storage cp campaigns.avro gs://${PROJECT_ID}

wget -q https://storage.googleapis.com/cloud-training/dataengineering/lab_assets/idegc/dataproc-templates.zip
unzip -q dataproc-templates.zip
cd dataproc-templates/python

# Build Python .egg distribution
python3 setup.py bdist_egg --output=dist/dataproc_templates_distribution.egg

# Submit GCSTOBIGQUERY PySpark batch job on Managed Spark runtime 2.3
gcloud dataproc batches submit pyspark main.py \
    --version=2.3 \
    --region=${REGION} \
    --project=${PROJECT_ID} \
    --deps-bucket=gs://${PROJECT_ID} \
    --py-files=dist/dataproc_templates_distribution.egg \
    --jars=file:///usr/lib/spark/connector/spark-avro.jar \
    --properties=dataproc.sparkBqConnector.uri=gs://spark-lib/bigquery/spark-bigquery-with-dependencies_2.13-0.42.3.jar \
    --labels=job_type=dataproc_template \
    -- \
    --template=GCSTOBIGQUERY \
    --gcs.bigquery.input.format=avro \
    --gcs.bigquery.input.location=gs://${PROJECT_ID} \
    --gcs.bigquery.input.inferschema=true \
    --gcs.bigquery.output.dataset=loadavro \
    --gcs.bigquery.output.table=campaigns \
    --gcs.bigquery.output.mode=overwrite \
    --gcs.bigquery.temp.bucket.name=${PROJECT_ID}-bqtemp