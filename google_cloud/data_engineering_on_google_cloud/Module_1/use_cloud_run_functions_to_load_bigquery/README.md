# Use Cloud Run Functions to Load BigQuery

## Overview

This lab demonstrates how to create, deploy, and test an event-driven **Cloud Run function** (`loadBigQueryFromAvro`) using the **Google Cloud SDK** to ingest **Apache Avro** files (`campaigns.avro`) uploaded to **Cloud Storage** into **BigQuery** (`loadavro.campaigns`). It covers configuring `PROJECT_ID` (`qwiklabs-gcp-04-82e3aeb15c11`), `PROJECT_NUMBER` (`388850145827`), and `REGION=us-east4`, enabling required APIs (`artifactregistry`, `cloudfunctions`, `cloudbuild`, `eventarc`, `run`, `logging`, `pubsub`), granting Eventarc and Pub/Sub IAM permissions, writing `index.js` with `@google-cloud/storage` and `@google-cloud/bigquery`, provisioning the Cloud Storage staging bucket and `loadavro` BigQuery dataset, deploying the Gen2 function (`nodejs26`) triggered on `google.storage.object.finalize`, uploading `campaigns.avro` to trigger ingestion, and verifying all 10 loaded rows in BigQuery along with function logs.

---

## Lab Objectives

- Set `PROJECT_ID` (`qwiklabs-gcp-04-82e3aeb15c11`) and `REGION=us-east4`, configure Cloud Run and Eventarc defaults, and enable the required Google Cloud APIs.
- Retrieve `PROJECT_NUMBER` (`388850145827`), grant `roles/eventarc.eventReceiver` to the default Compute Engine service account (`388850145827-compute@developer.gserviceaccount.com`), and grant `roles/pubsub.publisher` to the Cloud Storage service agent.
- Create `index.js` implementing `loadBigQueryFromAvro` to load uploaded `.avro` files into BigQuery (`loadavro` dataset) with `autodetect: true`, `CREATE_IF_NEEDED`, and `WRITE_TRUNCATE`.
- Create the Cloud Storage staging bucket (`gs://qwiklabs-gcp-04-82e3aeb15c11`) and the `loadavro` BigQuery dataset.
- Install `@google-cloud/storage` and `@google-cloud/bigquery`, deploy `loadBigQueryFromAvro` (`--gen2`, `--runtime nodejs26`) triggered on `google.storage.object.finalize`, and upload `campaigns.avro` to trigger the function.
- Query `loadavro.campaigns` via `bq query` and inspect Cloud Run function logs via `gcloud logging read`.

---

## Event-Driven Ingestion Architecture & Summary

```text
┌───────────────────────────────────────────────────────────┐
│                 Google Cloud Storage (GCS)                │
│  Staging Bucket: gs://qwiklabs-gcp-04-82e3aeb15c11 (us-east4)│
│    └── campaigns.avro (triggers object.finalize event)   │
└─────────────────────────────┬─────────────────────────────┘
                              │ Eventarc + Pub/Sub (us-east4)
                              │ Cloud Run Function: loadBigQueryFromAvro (nodejs26)
                              ▼
┌───────────────────────────────────────────────────────────┐
│                 Google BigQuery (us-east4)                │
│  Dataset: loadavro                                        │
│  Table:   loadavro.campaigns (AVRO autodetect, TRUNCATE)  │
└───────────────────────────────────────────────────────────┘
```

### Infrastructure & Function Summary

| Component | Resource Identifier | Configuration / Details |
| :--- | :--- | :--- |
| **Lab Project** | `qwiklabs-gcp-04-82e3aeb15c11` | Project number `388850145827`, student account `student-01-bc4793d6f874@qwiklabs.net`, region `us-east4` |
| **Region & Platform** | `us-east4` / `managed` | Configured for `compute/region`, `run/region`, `run/platform=managed`, and `eventarc/location` |
| **Enabled APIs** | `cloudfunctions`, `run`, `eventarc`, `cloudbuild`, `artifactregistry`, `logging`, `pubsub` | Enabled via `gcloud services enable` prior to deploying the function |
| **IAM Service Accounts** | `388850145827-compute@developer.gserviceaccount.com` & `service-388850145827@gs-project-accounts.iam.gserviceaccount.com` | Granted `roles/eventarc.eventReceiver` and `roles/pubsub.publisher` |
| **Cloud Run Function** | `loadBigQueryFromAvro` | Gen2 (`--gen2`), runtime `nodejs26`, memory `512Mi`, timeout `540s`, triggered on `google.storage.object.finalize` |
| **Staging & Target** | `gs://qwiklabs-gcp-04-82e3aeb15c11` → `loadavro.campaigns` | Reads `.avro` object from GCS and loads into `loadavro` (`sourceFormat: 'AVRO'`, `autodetect: true`, `WRITE_TRUNCATE`) |

---

## Directory Structure

```text
use_cloud_run_functions_to_load_bigquery/
├── screenshots/                        # 25 step-by-step execution screenshots (.PNG)
├── src/
│   ├── setup_and_deploy.sh             # APIs, IAM bindings, bucket/dataset creation, npm install, and deploy
│   ├── index.js                        # Cloud Run function loadBigQueryFromAvro (GCS Avro to BigQuery)
│   └── verify_campaigns_and_logs.sql   # BigQuery query inspecting loaded rows in loadavro.campaigns
└── README.md                           # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/setup_and_deploy.sh`

```bash
#!/bin/bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION=us-east4
export PROJECT_NUMBER=$(gcloud projects describe $PROJECT_ID --format='value(projectNumber)')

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
wget [https://storage.googleapis.com/cloud-training/dataengineering/lab_assets/idegc/campaigns.avro](https://storage.googleapis.com/cloud-training/dataengineering/lab_assets/idegc/campaigns.avro)
gcloud storage cp campaigns.avro gs://$PROJECT_ID
```

### `src/index.js`

```javascript
/**
 * index.js Cloud Function - Avro on GCS to BQ
 */
const {Storage} = require('@google-cloud/storage');
const {BigQuery} = require('@google-cloud/bigquery');

const storage = new Storage();
const bigquery = new BigQuery();

exports.loadBigQueryFromAvro = async (event, context) => {
    try {
        // Check for valid event data and extract bucket name
        if (!event || !event.bucket) {
            throw new Error('Invalid event data. Missing bucket information.');
        }

        const bucketName = event.bucket;
        const fileName = event.name;

        // BigQuery configuration
        const datasetId = 'loadavro';
        const tableId = fileName.replace('.avro', ''); 

        const options = {
            sourceFormat: 'AVRO',
            autodetect: true, 
            createDisposition: 'CREATE_IF_NEEDED',
            writeDisposition: 'WRITE_TRUNCATE',     
        };

        // Load job configuration
        const loadJob = bigquery
            .dataset(datasetId)
            .table(tableId)
            .load(storage.bucket(bucketName).file(fileName), options);

        await loadJob;
        console.log(`Job ${loadJob.id} completed. Created table ${tableId}.`);

    } catch (error) {
        console.error('Error loading data into BigQuery:', error);
        throw error; 
    }
};
```

### `src/verify_campaigns_and_logs.sql`

```sql
-- Verify rows loaded into BigQuery by loadBigQueryFromAvro
SELECT *
FROM `loadavro.campaigns`;
```

---

## Step-by-Step Execution & Verification Evidence

### Lab Setup, APIs & IAM Permissions (Tasks 1–2)

1. **Lab Initialization:** Started **Use Cloud Run Functions to Load BigQuery** and retrieved temporary credentials (`student-01-bc4793d6f874@qwiklabs.net`, `Project ID: qwiklabs-gcp-04-82e3aeb15c11`).
   ![Lab Overview and Credentials](screenshots/01_lab_overview_credentials.PNG)

2. **GCP Account Welcome:** Accepted the temporary account notice (**I understand**).
   ![GCP Account Welcome](screenshots/02_gcp_account_welcome.PNG)

3. **Terms of Service Agreement:** Selected country (`Spain`), accepted the Google Cloud Platform Terms of Service, and clicked **Agree and continue**.
   ![GCP Terms of Service](screenshots/03_gcp_terms_of_service.PNG)

4. **GCP Console Overview:** Opened the Google Cloud Console for project `qwiklabs-gcp-04-82e3aeb15c11` (project number `388850145827`).
   ![GCP Dashboard Overview](screenshots/04_gcp_dashboard_overview.PNG)

5. **Cloud Shell & Project ID Variable:** Opened Cloud Shell and exported `PROJECT_ID=$(gcloud config get-value project)`.
   ![Cloud Shell Set Project ID](screenshots/05_cloud_shell_set_project_id.PNG)

6. **Setting Region Variable:** Exported `REGION=us-east4` and updated `compute/region`.
   ![Cloud Shell Set Region](screenshots/06_cloud_shell_set_region.PNG)

7. **Setting Cloud Run & Eventarc Configuration:** Configured `run/region`, `run/platform=managed`, and `eventarc/location` to `us-east4`.
   ![Cloud Shell Set Run and Eventarc Config](screenshots/07_cloud_shell_set_run_eventarc_config.PNG)

8. **Enabling Required APIs:** Enabled `artifactregistry.googleapis.com`, `cloudfunctions.googleapis.com`, `cloudbuild.googleapis.com`, `eventarc.googleapis.com`, `run.googleapis.com`, `logging.googleapis.com`, and `pubsub.googleapis.com`.
   ![Cloud Shell Enable APIs](screenshots/08_cloud_shell_enable_apis.PNG)

9. **Setting Project Number Variable:** Exported `PROJECT_NUMBER=$(gcloud projects describe$PROJECT_ID --format='value(projectNumber)')` (`388850145827`).
   ![Cloud Shell Set Project Number](screenshots/09_cloud_shell_set_project_number.PNG)

10. **Granting Eventarc Event Receiver Role:** Granted `roles/eventarc.eventReceiver` to `388850145827-compute@developer.gserviceaccount.com`.
    ![Cloud Shell IAM Eventarc Receiver](screenshots/10_cloud_shell_iam_eventarc_receiver.PNG)

11. **Creating Storage Identity & Granting Pub/Sub Publisher:** Created the Cloud Storage service identity and granted `roles/pubsub.publisher` to `service-388850145827@gs-project-accounts.iam.gserviceaccount.com`.
    ![Cloud Shell Storage Identity and PubSub](screenshots/11_cloud_shell_storage_identity_pubsub.PNG)

---

### Function Creation, Infrastructure & Deployment (Tasks 3–5)

12. **Creating `index.js`:** Opened `nano index.js` in Cloud Shell to write `loadBigQueryFromAvro`.
    ![Cloud Shell Create index.js](screenshots/12_cloud_shell_create_index_js.PNG)

13. **Task 3 Checkpoint Verified:** Validated **Create a function.** (*Assessment Completed!*).
    ![Task 3 Checkpoint Verified](screenshots/13_task3_checkpoint_verified.PNG)

14. **Creating Cloud Storage Bucket:** Created `gs://$PROJECT_ID` (`gs://qwiklabs-gcp-04-82e3aeb15c11`) in `us-east4`.
    ![Cloud Shell Create GCS Bucket](screenshots/14_cloud_shell_create_gcs_bucket.PNG)

15. **Creating BigQuery Dataset:** Created dataset `loadavro` using `bq mk -d loadavro`.
    ![Cloud Shell Create BQ Dataset](screenshots/15_cloud_shell_create_bq_dataset.PNG)

16. **Task 4 Checkpoint Verified:** Validated **Create a Cloud Storage bucket and BigQuery dataset.** (*Assessment Completed!*).
    ![Task 4 Checkpoint Verified](screenshots/16_task4_checkpoint_verified.PNG)

17. **Installing Node.js Dependencies:** Installed `@google-cloud/storage` and `@google-cloud/bigquery` in Cloud Shell.
    ![Cloud Shell npm Install](screenshots/17_cloud_shell_npm_install.PNG)

18. **Deploying Cloud Run Function:** After an initial Eventarc service agent propagation error (`400`), re-ran `gcloud functions deploy loadBigQueryFromAvro` (`--gen2`, `--runtime nodejs26`) and completed deployment.
    ![Cloud Shell Deploy Function](screenshots/18_cloud_shell_deploy_function.PNG)

19. **Listing Eventarc Triggers:** Verified trigger `loadbigqueryfromavro-163789` (`google.cloud.storage.object.v1.finalized`) in `us-east4`.
    ![Cloud Shell List Eventarc Triggers](screenshots/19_cloud_shell_list_eventarc_triggers.PNG)

20. **Downloading `campaigns.avro`:** Downloaded `campaigns.avro` (`1067` bytes) into Cloud Shell using `wget`.
    ![Cloud Shell Download campaigns.avro](screenshots/20_cloud_shell_download_campaigns_avro.PNG)

21. **Uploading `campaigns.avro` to GCS:** Copied `campaigns.avro` to `gs://qwiklabs-gcp-04-82e3aeb15c11` to trigger `loadBigQueryFromAvro`.
    ![Cloud Shell Upload campaigns.avro](screenshots/21_cloud_shell_upload_campaigns_avro.PNG)

22. **Task 5 Checkpoint Verified:** Validated **Deploy a function.** (*Assessment Completed!*).
    ![Task 5 Checkpoint Verified](screenshots/22_task5_checkpoint_verified.PNG)

---

### Verifying BigQuery Data, Logs & Lab Completion (Tasks 6–7)

23. **Querying `loadavro.campaigns` in BigQuery:** Executed `bq query --use_legacy_sql=false 'SELECT * FROM `loadavro.campaigns`;'` and verified the loaded campaign records (`created_at`, `period`, `campaign_name`, `amount`, `advertising_channel`, `bid_type`, `id`).
    ![Cloud Shell bq query Campaigns](screenshots/23_cloud_shell_bq_query_campaigns.PNG)

24. **Inspecting Cloud Run Function Logs:** Ran `gcloud logging read "resource.labels.service_name=loadBigQueryFromAvro"` to examine logs for `loadBigQueryFromAvro` (`loadbigqueryfromavro-00001-xap` in `us-east4`).
    ![Cloud Shell View Function Logs](screenshots/24_cloud_shell_view_function_logs.PNG)

25. **Lab Completion:** Completed **Use Cloud Run Functions to Load BigQuery** with **Score: 100 / 100** and **End** button available.
    ![Lab Completed Score 100](screenshots/25_lab_completed_score_100_end.PNG)
