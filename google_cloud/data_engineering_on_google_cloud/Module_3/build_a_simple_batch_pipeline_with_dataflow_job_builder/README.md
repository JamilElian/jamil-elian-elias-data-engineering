# Build a Simple Batch Pipeline with Dataflow Job Builder (OCBL474)

## Overview

This hands-on lab demonstrates how to build, launch, monitor, and verify a managed batch data pipeline using **Dataflow job builder**. Working in project `qwiklabs-gcp-04-4d0c68047f02` (`us-west4`) with account `student-01-5ee60a151017@qwiklabs.net`, the pipeline reads `gs://qwiklabs-gcp-04-4d0c68047f02-input-bucket/source/loan_applications.csv` (`1,000` records), filters rows with Python expression `status == 'Approved'` (`330` records), writes the results into `loan_data.approved_loans`, and finishes with **Score: 100 / 100**.

---

## Lab Objectives

- Verify pre-provisioned Cloud Storage buckets (`input-bucket` and `staging-bucket`), inspect `source/loan_applications.csv`, and create the `loan_data` dataset in `us-west4`.
- Build a batch pipeline named `filter-approved-loans` using Dataflow job builder (`read_loan_applications` -> `filter_for_approved` -> `write_to_bigquery`).
- Configure runtime options (`us-west4`, `e2-standard-2`, `regions/us-west4/subnetworks/dataflow-subnet`, and staging bucket) and launch the job.
- Monitor the DAG and step metrics (`1,000` read -> `330` filtered -> `330` written) until `Succeeded`.
- Verify the schema, row count (`330`), and `Approved` status values in BigQuery.

---

## Pipeline Architecture

```text
┌────────────────────────────────────────────────────────────────┐
│ Cloud Storage (us-west4)                                       │
│  └── gs://qwiklabs-gcp-04-4d0c68047f02-input-bucket            │
│        └── source/loan_applications.csv (1,000 records)        │
└───────────────────────────────┬────────────────────────────────┘
                                │ read_loan_applications (CSV)
                                ▼
┌────────────────────────────────────────────────────────────────┐
│ Dataflow Job Builder: filter-approved-loans (Apache Beam YAML) │
│  ├── filter_for_approved: Filter (Python) status == 'Approved' │
│  │     └── 330 matching records (17.4 KB)                      │
│  ├── Runtime: e2-standard-2, dataflow-subnet, staging-bucket   │
│  └── write_to_bigquery -> loan_data.approved_loans             │
└────────────────────────────────────────────────────────────────┘
```

### Lab Summary & Configuration Details

| Area | Identifier / Details | Configuration / Outcome |
| :--- | :--- | :--- |
| **Lab & Score** | `OCBL474` — Build a Simple Batch Pipeline with Dataflow Job Builder | Account `student-01-5ee60a151017@qwiklabs.net`; project `qwiklabs-gcp-04-4d0c68047f02`; region `us-west4`; **Score: 100 / 100** |
| **Source & Dataset** | `loan_applications.csv` / `loan_data` | `1,000` CSV rows in `source/`; destination dataset created in `us-west4` |
| **Dataflow Job** | `filter-approved-loans` | Job ID `2026-12-22_11_07_37-4984674573470000122`; Apache Beam Python 3.11 SDK `2.78.0`; `e2-standard-2` (`2 vCPU`, `8 GB`); `Succeeded` (`11 min 11 sec`) |
| **Element Metrics** | DAG step flow | `read_loan_applications`: `1,000` -> `filter_for_approved`: `330` -> `write_to_bigquery`: `330` |
| **BigQuery Output** | `loan_data.approved_loans` | Auto-detected 7-column schema; `total_records = 330`; sample rows confirm `status = Approved` |

---

## Source Code (`src/`)

### `src/01_explore_and_create_dataset.sh`

```bash
PROJECT_ID="qwiklabs-gcp-04-4d0c68047f02"
REGION="us-west4"
INPUT_BUCKET="gs://${PROJECT_ID}-input-bucket"

# Preview CSV header and first 5 rows
gcloud storage cat "${INPUT_BUCKET}/source/loan_applications.csv" | head -n 6

# Create destination BigQuery dataset in the lab region
bq --location="${REGION}" mk --dataset \
  "${PROJECT_ID}:loan_data"
```

### `src/02_monitor_dataflow_job.sh`

```bash
REGION="us-west4"

gcloud dataflow jobs list --region="${REGION}"
```

### `src/03_verify_approved_loans.sql`

```sql
-- Count the total number of approved loan records loaded into BigQuery
SELECT count(*) AS total_records
FROM `loan_data.approved_loans`;

-- Retrieve 10 sample rows to confirm that every record has status set to Approved
SELECT *
FROM `loan_data.approved_loans`
LIMIT 10;
```

---

## Directory Structure

```text
build_a_simple_batch_pipeline_with_dataflow_job_builder/
├── screenshots/ # Step-by-step execution screenshots (.PNG)
├── src/
│   ├── 01_explore_and_create_dataset.sh
│   ├── 02_monitor_dataflow_job.sh
│   └── 03_verify_approved_loans.sql
└── README.md    # Lab documentation, architecture diagram, CLI/SQL scripts, and verification evidence
```

---

## Step-by-Step Execution & Verification Evidence

1. **Lab Overview & Credentials:** Opened `OCBL474` (`Score: 0 / 100`, `1h 29m left`) with project `qwiklabs-gcp-04-4d0c68047f02` in `us-west4`.
   ![Lab Overview](screenshots/01_lab_overview_credentials.PNG)

2. **Account Welcome:** Accepted account notice for `student-01-5ee60a151017@qwiklabs.net`.
   ![Account Welcome](screenshots/02_account_welcome_i_understand.PNG)

3. **Cloud Terms:** Selected `Spain` and accepted Google Cloud Terms of Service.
   ![GCP Terms](screenshots/03_gcp_welcome_spain_agree_continue.PNG)

4. **Cloud Storage Navigation:** Opened `Cloud Storage > Buckets`.
   ![Storage Nav](screenshots/04_gcp_nav_cloud_storage_buckets.PNG)

5. **Buckets Verified:** Confirmed `input-bucket` and `staging-bucket` in `us-west4`.
   ![Buckets List](screenshots/05_buckets_list_input_staging.PNG)

6. **Source File Present:** Verified `source/loan_applications.csv` (`48.4 KB`).
   ![Source File](screenshots/06_input_bucket_source_loan_csv.PNG)

7. **CSV Preview:** Streamed header and first 5 rows in Cloud Shell.
   ![CSV Preview](screenshots/07_cloudshell_preview_loan_csv.PNG)

8. **Dataset Created:** Created `loan_data` in `us-west4`.
   ![Dataset Created](screenshots/08_cloudshell_create_bq_dataset.PNG)

9. **Task 1 Verified:** Completed *Explore your environment and create the BigQuery dataset*.
   ![Task 1 Verified](screenshots/09_task1_env_and_dataset_verified.PNG)

10. **Dataflow Builder Entry:** Clicked *Create Job From Builder*.
    ![Builder Entry](screenshots/10_dataflow_jobs_create_from_builder.PNG)

11. **Source Configured:** Set `filter-approved-loans` (Batch) and CSV source `read_loan_applications`.
    ![Source Configured](screenshots/11_builder_job_and_csv_source.PNG)

12. **Transforms & Sinks Section:** Opened *Add a transform* in the builder.
    ![Transforms Section](screenshots/12_builder_add_transform_section.PNG)

13. **Python Filter Configured:** Set `filter_for_approved` with `status == 'Approved'`.
    ![Python Filter](screenshots/13_builder_python_filter_transform.PNG)

14. **BigQuery Sink Configured:** Set `write_to_bigquery` to create `loan_data.approved_loans`.
    ![BigQuery Sink](screenshots/14_builder_bigquery_sink.PNG)

15. **Endpoint & Staging:** Set `us-west4 (Las Vegas)` and `staging-bucket` as temporary location.
    ![Endpoint Staging](screenshots/15_options_endpoint_and_temp_bucket.PNG)

16. **Worker Sizing:** Configured `us-west4`, series `E2`, machine type `e2-standard-2`.
    ![Worker Sizing](screenshots/16_options_worker_region_and_machine.PNG)

17. **Subnetwork & Launch:** Configured `regions/us-west4/subnetworks/dataflow-subnet` and clicked *Run job*.
    ![Subnetwork Launch](screenshots/17_options_subnetwork_and_run_job.PNG)

18. **Job Queued:** Confirmed `filter-approved-loans` in `Queued` state.
    ![Job Queued](screenshots/18_job_queued_in_dataflow.PNG)

19. **Task 2 Verified:** Completed *Build and launch the Dataflow job*.
    ![Task 2 Verified](screenshots/19_task2_launch_job_verified.PNG)

20. **CLI Job Check:** Ran `gcloud dataflow jobs list --region=us-west4` while queued.
    ![CLI Check](screenshots/20_cloudshell_jobs_list_empty.PNG)

21. **Job Starting:** Verified Apache Beam Python 3.11 SDK `2.78.0` in `Starting`.
    ![Job Starting](screenshots/21_job_starting_sdk_info.PNG)

22. **Pipeline Options:** Confirmed `e2-standard-2` and `us-west4` options.
    ![Pipeline Options](screenshots/22_pipeline_options_e2_standard_2.PNG)

23. **Job Running:** Observed DAG stages in `Running` state.
    ![Job Running](screenshots/23_job_running_dag_stages.PNG)

24. **Job Succeeded:** Completed in `11 min 11 sec` (`2 vCPU`, `8 GB`).
    ![Job Succeeded](screenshots/24_job_succeeded_dag_metrics.PNG)

25. **Source Elements:** Confirmed `read_loan_applications` added `1,000` elements.
    ![Source Elements](screenshots/25_step_read_1000_elements.PNG)

26. **Filtered Elements:** Confirmed `filter_for_approved` added `330` elements.
    ![Filtered Elements](screenshots/26_step_filter_330_elements.PNG)

27. **Sink Elements:** Confirmed `write_to_bigquery` received `330` elements.
    ![Sink Elements](screenshots/27_step_sink_330_elements.PNG)

28. **BigQuery Navigation:** Opened BigQuery from the navigation menu.
    ![BQ Nav](screenshots/28_gcp_nav_bigquery.PNG)

29. **Schema Verified:** Inspected auto-detected 7-column schema of `loan_data.approved_loans`.
    ![Schema Verified](screenshots/29_bq_approved_loans_schema.PNG)

30. **Row Count Verified:** `SELECT count(*) AS total_records FROM loan_data.approved_loans` returned `330`.
    ![Row Count](screenshots/30_bq_count_330_records.PNG)

31. **Sample Rows Verified:** `SELECT * FROM loan_data.approved_loans LIMIT 10` confirmed `status = Approved`.
    ![Sample Rows](screenshots/31_bq_sample_approved_loans.PNG)

32. **Task 3 Verified:** Completed *Monitor the Dataflow job and verify the results in BigQuery*.
    ![Task 3 Verified](screenshots/32_task3_monitor_and_verify_verified.PNG)

33. **Lab Completed (`Score: 100 / 100`):** Finished `OCBL474` with `100 / 100` (`42m left`).
    ![Lab Completed](screenshots/33_lab_completed_score_100_end.PNG)
