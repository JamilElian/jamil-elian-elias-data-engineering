# Use Managed Spark to Load BigQuery

## Overview

This lab demonstrates how to configure a Google Cloud environment for serverless Apache Spark execution and run a PySpark batch workload on **Managed Service for Apache Spark** (`ID: CBL531`) to ingest **Apache Avro** files (`campaigns.avro`) from **Cloud Storage** into **BigQuery** (`loadavro.campaigns`) using the open-source **GCSTOBIGQUERY** template. It covers enabling Private Google Access on the `default` VPC subnet, provisioning primary staging and temporary `-bqtemp` Cloud Storage buckets, creating the target BigQuery dataset, packaging the Python template distribution into a `.egg` archive, submitting a runtime `2.3` batch job with Avro and BigQuery connectors, and verifying schema inference and loaded records via `bq query`.

---

## Lab Objectives

- Enable Private Google Access on the `default` subnet (`us-central1`) and provision primary (`gs://qwiklabs-gcp-03-64b0bd85593d`) and temporary (`gs://qwiklabs-gcp-03-64b0bd85593d-bqtemp`) Cloud Storage buckets along with the `loadavro` BigQuery dataset.
- Download `campaigns.avro`, upload it to Cloud Storage, and unpack `dataproc-templates.zip` in Cloud Shell.
- Package `dist/dataproc_templates_distribution.egg` and submit `main.py` with the `GCSTOBIGQUERY` template on Managed Spark runtime `2.3` (`spark-avro.jar` and Scala `2.13` BigQuery connector).
- Query `loadavro.campaigns` in BigQuery to confirm automatic schema inference and all 10 ingested campaign records.

---

## Serverless Spark Ingestion Architecture & Summary

```text
┌───────────────────────────────────────────────────────────┐
│                 Google Cloud Storage (GCS)                │
│  Primary Bucket: gs://qwiklabs-gcp-03-64b0bd85593d        │
│    ├── campaigns.avro                                     │
│    └── main.py + dataproc_templates_distribution.egg      │
│  Temp Bucket:    gs://qwiklabs-gcp-03-64b0bd85593d-bqtemp │
└─────────────────────────────┬─────────────────────────────┘
                              │ VPC Private Google Access (us-central1)
                              │ Managed Spark Runtime 2.3 (GCSTOBIGQUERY)
                              ▼
┌───────────────────────────────────────────────────────────┐
│                 Google BigQuery (us-central1)             │
│  Dataset: loadavro                                        │
│  Table:   loadavro.campaigns (Schema inferred from Avro)  │
└───────────────────────────────────────────────────────────┘
```

### Infrastructure & Batch Job Summary

| Component | Resource Identifier | Configuration / Details |
| :--- | :--- | :--- |
| **Lab Project** | `qwiklabs-gcp-03-64b0bd85593d` | Temporary student account `student-01-dc5d598a7968@qwiklabs.net`, region `us-central1` |
| **VPC Network / Subnet** | `default` (`us-central1`) | Private Google Access enabled (`--enable-private-ip-google-access`) for internal-only Spark nodes |
| **Primary GCS Bucket** | `gs://qwiklabs-gcp-03-64b0bd85593d` | Region `us-central1`; stores `campaigns.avro` and stages PySpark driver & `.egg` dependencies |
| **BQ Temp GCS Bucket** | `gs://qwiklabs-gcp-03-64b0bd85593d-bqtemp` | Region `us-central1`; stages intermediate files for the Spark BigQuery connector |
| **BigQuery Dataset & Table** | `loadavro.campaigns` | Dataset `loadavro`; table created with `overwrite` mode and inferred Avro schema (7 columns, 10 rows) |
| **Managed Spark Batch Job** | Batch `2173603a4734463f9d959cf0343db4c2` | Runtime `2.3`, PySpark template `GCSTOBIGQUERY`, `spark-avro.jar`, BigQuery connector `2.13-0.42.3.jar` |

---

## Directory Structure

```text
use_managed_spark_to_load_bigquery/
├── screenshots/                        # 21 step-by-step execution screenshots (.PNG)
├── src/
│   ├── setup_environment.sh            # Subnet Private Google Access, GCS buckets, and BigQuery dataset setup
│   ├── submit_spark_avro_to_bigquery.sh# Asset staging, .egg build, and Managed Spark batch submission
│   └── verify_campaigns_table.sql      # BigQuery query validating inferred schema and loaded records
└── README.md                           # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/setup_environment.sh`

```bash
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
```

### `src/submit_spark_avro_to_bigquery.sh`

```bash
#!/bin/bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"

# Download sample Avro file, upload to GCS, and prepare Dataproc templates
wget -q [https://storage.googleapis.com/cloud-training/dataengineering/lab_assets/idegc/campaigns.avro](https://storage.googleapis.com/cloud-training/dataengineering/lab_assets/idegc/campaigns.avro)
gcloud storage cp campaigns.avro gs://${PROJECT_ID}

wget -q [https://storage.googleapis.com/cloud-training/dataengineering/lab_assets/idegc/dataproc-templates.zip](https://storage.googleapis.com/cloud-training/dataengineering/lab_assets/idegc/dataproc-templates.zip)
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
```

### `src/verify_campaigns_table.sql`

```sql
-- Verify schema inference and loaded Avro records in BigQuery
SELECT
  created_at,
  period,
  campaign_name,
  amount,
  advertising_channel,
  bid_type,
  id
FROM `qwiklabs-gcp-03-64b0bd85593d.loadavro.campaigns`
ORDER BY id;
```

---

## Step-by-Step Execution & Verification Evidence

### Lab Setup & Environment Configuration (Task 1)

1. **Lab Initialization:** Started **Use Managed Spark to Load BigQuery** (`ID: CBL531`) and retrieved lab credentials (`Project ID: qwiklabs-gcp-03-64b0bd85593d`, `Region: us-central1`).
   ![Lab Setup and Credentials](screenshots/01_lab_setup_and_credentials.PNG)

2. **GCP Account Welcome:** Accepted the initial sandbox account notice (**I understand**).
   ![GCP Account Welcome](screenshots/02_gcp_account_welcome.PNG)

3. **Terms of Service Agreement:** Selected country (`Spain`), accepted the Google Cloud Platform Terms of Service, and clicked **Agree and continue**.
   ![GCP Terms of Service](screenshots/03_gcp_terms_of_service.PNG)

4. **Cloud Shell Authentication & Project Verification:** Opened Cloud Shell and verified the active account and project ID (`qwiklabs-gcp-03-64b0bd85593d`) using `gcloud auth list` and `gcloud config list project`.
   ![Cloud Shell gcloud auth and project](screenshots/04_cloud_shell_gcloud_auth_and_project.PNG)

5. **Enabling Private Google Access:** Updated the `default` subnet in `us-central1` with `--enable-private-ip-google-access`.
   ![Cloud Shell Enable Private Google Access](screenshots/05_cloud_shell_enable_private_google_access.PNG)

6. **Creating Primary GCS Bucket:** Created `gs://qwiklabs-gcp-03-64b0bd85593d` in `us-central1` for source data and job dependencies.
   ![Cloud Shell Create Primary Bucket](screenshots/06_cloud_shell_create_primary_bucket.PNG)

7. **Creating Temporary BigQuery GCS Bucket:** Created `gs://qwiklabs-gcp-03-64b0bd85593d-bqtemp` in `us-central1` for the Spark BigQuery connector.
   ![Cloud Shell Create bqtemp Bucket](screenshots/07_cloud_shell_create_bqtemp_bucket.PNG)

8. **Creating Target BigQuery Dataset:** Created dataset `loadavro` using `bq mk -d loadavro`.
   ![Cloud Shell Create BigQuery Dataset loadavro](screenshots/08_cloud_shell_create_bigquery_dataset_loadavro.PNG)

9. **Task 1 Checkpoint Verified:** Validated **Complete environment configuration tasks** (*Assessment Completed!*).
   ![Task 1 Checkpoint Verified](screenshots/09_task1_checkpoint_verified.PNG)

---

### Downloading & Staging Lab Assets (Task 2)

10. **Downloading `campaigns.avro`:** Downloaded the sample Avro file into Cloud Shell using `wget`.
    ![Cloud Shell Download campaigns.avro](screenshots/10_cloud_shell_download_campaigns_avro.PNG)

11. **Uploading `campaigns.avro` to GCS:** Copied `campaigns.avro` to `gs://qwiklabs-gcp-03-64b0bd85593d` using `gcloud storage cp`.
    ![Cloud Shell Upload campaigns.avro](screenshots/11_cloud_shell_upload_campaigns_avro.PNG)

12. **Downloading Managed Spark Templates:** Downloaded `dataproc-templates.zip` into Cloud Shell using `wget`.
    ![Cloud Shell Download dataproc-templates](screenshots/12_cloud_shell_download_dataproc_templates.PNG)

13. **Extracting Templates Archive:** Extracted `dataproc-templates.zip` using `unzip`.
    ![Cloud Shell Unzip dataproc-templates](screenshots/13_cloud_shell_unzip_dataproc_templates.PNG)

14. **Navigating to Python Templates Directory:** Changed into `dataproc-templates/python` containing `main.py` and `setup.py`.
    ![Cloud Shell cd Python Templates](screenshots/14_cloud_shell_cd_python_templates.PNG)

15. **Task 2 Checkpoint Verified:** Validated **Download lab assets** (*Assessment Completed!*).
    ![Task 2 Checkpoint Verified](screenshots/15_task2_checkpoint_verified.PNG)

---

### Packaging & Submitting Managed Spark Batch Job (Task 3)

16. **Building Python `.egg` Distribution:** Built `dist/dataproc_templates_distribution.egg` with `python3 setup.py bdist_egg`.
    ![Cloud Shell Build egg Distribution](screenshots/16_cloud_shell_build_egg_distribution.PNG)

17. **Submitting `GCSTOBIGQUERY` Batch Workload:** Submitted `main.py` (`Batch [2173603a4734463f9d959cf0343db4c2] submitted.`) on Managed Spark runtime `2.3` with `spark-avro.jar`, Scala `2.13` BigQuery connector, and `GCSTOBIGQUERY` parameters.
    ![Cloud Shell Submit GCSTOBIGQUERY Batch](screenshots/17_cloud_shell_submit_gcstobigquery_batch.PNG)

18. **Task 3 Checkpoint Verified:** Validated **Configure and execute the Spark code** (*Assessment Completed!*).
    ![Task 3 Checkpoint Verified](screenshots/18_task3_checkpoint_verified.PNG)

---

### Verifying BigQuery Table & Inferred Schema (Task 4)

19. **Batch Completion & BigQuery Verification:** Confirmed `Batch [2173603a4734463f9d959cf0343db4c2] finished.` and queried `loadavro.campaigns` via `bq query --use_legacy_sql=false`, verifying all 10 rows and 7 Avro-inferred columns (`created_at`, `period`, `campaign_name`, `amount`, `advertising_channel`, `bid_type`, `id`).
    ![Cloud Shell Batch Finished and bq query](screenshots/19_cloud_shell_batch_finished_and_bq_query.PNG)

20. **Task 4 Checkpoint Verified:** Validated **Confirm that the data is loaded into BigQuery** (*Assessment Completed!*).
    ![Task 4 Checkpoint Verified](screenshots/20_task4_checkpoint_verified.PNG)

21. **Lab Completion:** Completed **Use Managed Spark to Load BigQuery** (`ID: CBL531`) with **Score: 100 / 100** and clicked **End**.
    ![Lab Completed Score 100](screenshots/21_lab_completed_score_100_end.PNG)
