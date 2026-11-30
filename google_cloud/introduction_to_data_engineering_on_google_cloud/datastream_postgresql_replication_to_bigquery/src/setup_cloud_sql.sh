#!/bin/bash
# Enable Cloud SQL Admin API and provision PostgreSQL 14 instance with logical decoding enabled
gcloud services enable sqladmin.googleapis.com

POSTGRES_INSTANCE=postgres-db
DATASTREAM_IPS=34.72.28.29,34.67.234.134,34.67.6.157,34.72.239.218,34.71.242.81

gcloud sql instances create ${POSTGRES_INSTANCE} \
    --database-version=POSTGRES_14 \
    --cpu=2 --memory=10GB \
    --authorized-networks=${DATASTREAM_IPS} \
    --region=us-central1 \
    --root-password pwd \
    --database-flags=cloudsql.logical_decoding=on