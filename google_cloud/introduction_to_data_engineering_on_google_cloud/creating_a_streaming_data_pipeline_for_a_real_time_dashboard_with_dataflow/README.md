# Creating a Streaming Data Pipeline for a Real-Time Dashboard with Dataflow

## Overview

This lab demonstrates how to build a real-time streaming data pipeline on **Google Cloud Platform** (`ID: CBL023`) to monitor NYC taxi ride metrics—including revenue, passenger count, ride status, and per-minute aggregations—and visualize the results in **Data Studio / Looker Studio**. It covers creating the `taxirides` dataset and `timestamp`-partitioned `taxirides.realtime` table in `europe-west1`, staging `schema.json`, `transform.js`, and `rt_taxidata.csv` in Cloud Storage, restarting `dataflow.googleapis.com`, running the `Cloud Storage Text to BigQuery (Stream)` template job (`streaming-taxi-pipeline`) with the `transform` JavaScript UDF on `e2-medium` workers, querying and aggregating streaming records in BigQuery, stopping the Dataflow job (`Cancel`), and building both a combined per-minute chart and an `enroute` time-series chart in Data Studio / Looker Studio.

---

## Lab Objectives

- Create the `taxirides` dataset and `timestamp`-partitioned `taxirides.realtime` table in `europe-west1` via Cloud Shell (`bq mk`) and verify the BigQuery console workflow.
- Copy `schema.json`, `transform.js`, and `rt_taxidata.csv` from `gs://cloud-training/bdml/taxisrcdata/` into the lab Cloud Storage bucket (`/tmp`).
- Restart `dataflow.googleapis.com` and launch the `streaming-taxi-pipeline` streaming template job in `europe-west1` with the `transform` JavaScript UDF and `e2-medium` worker configuration (`1` initial worker, `2` max workers).
- Inspect streaming records in BigQuery, compute per-minute aggregations (`total_rides`, `total_revenue`, `total_passengers`) with `dashboard_sort`, and save the query.
- Stop the Dataflow job (`Cancel`) to free up resources and build real-time visualizations (combined chart and `ride_status = 'enroute'` time-series chart at `Date Hour Minute` granularity) in Data Studio / Looker Studio.

---

## Streaming Pipeline & Real-Time Dashboard Architecture

```text
┌───────────────────────────────────────────────────────────┐
│                 Google Cloud Storage (GCS)                │
│  Bucket: gs://qwiklabs-gcp-02-fc9666fad0b5-bucket/tmp/    │
│    ├── rt_taxidata.csv                                    │
│    ├── schema.json                                        │
│    └── transform.js (UDF: transform)                      │
└─────────────────────────────┬─────────────────────────────┘
                              │ Cloud Storage Text to BigQuery (Stream)
                              │ Job: streaming-taxi-pipeline (europe-west1)
                              ▼
┌───────────────────────────────────────────────────────────┐
│                 Google BigQuery (europe-west1)            │
│  Dataset: taxirides                                       │
│  Table:   taxirides.realtime (Partitioned by timestamp)   │
│  Queries: Raw sample + Per-minute CTE/window aggregation  │
└─────────────────────────────┬─────────────────────────────┘
                              │ Custom Query / Saved Query
                              ▼
┌───────────────────────────────────────────────────────────┐
│              Data Studio / Looker Studio                  │
│  1. Combo chart: total_rides, total_passengers,           │
│     total_revenue sorted ascending by dashboard_sort      │
│  2. Time series chart: meter_reading by Date Hour Minute  │
│     timestamp for ride_status = 'enroute'                 │
└───────────────────────────────────────────────────────────┘
```

### Pipeline & Visualization Summary

| Component | Resource Identifier | Configuration / Details |
| :--- | :--- | :--- |
| **Lab Project** | `qwiklabs-gcp-02-fc9666fad0b5` | Temporary student account `student-01-d1db3b3397ed@qwiklabs.net`, region `europe-west1` |
| **Staging GCS Bucket** | `gs://qwiklabs-gcp-02-fc9666fad0b5-bucket` | Stages `rt_taxidata.csv`, `schema.json`, `transform.js`, and Dataflow temporary files under `/tmp` |
| **BigQuery Dataset & Table** | `taxirides.realtime` | Location `europe-west1`; time-partitioned by `timestamp` with 9 columns (`ride_id` through `passenger_count`) |
| **Dataflow Streaming Job** | `streaming-taxi-pipeline` | Region `europe-west1`; template `Cloud Storage Text to BigQuery (Stream)`, UDF `transform`, `e2-medium` (`1` / `2` workers) |
| **Reporting SQL Query** | `taxirides.realtime` CTE + `ROW_NUMBER()` | Truncates `timestamp` to `MINUTE` (`UTC`), aggregates `total_rides`, `total_revenue`, `total_passengers`, and generates `dashboard_sort` |
| **Dashboards** | Data Studio / Looker Studio | Combined chart (`dashboard_sort` ascending) + time-series chart (`timestamp` as `Date Hour Minute`, `meter_reading` for `enroute`) |

---

## Directory Structure

```text
creating_a_streaming_data_pipeline_for_a_real_time_dashboard_with_dataflow/
├── screenshots/                               # 67 step-by-step execution screenshots (.PNG)
├── src/
│   ├── setup_bigquery_and_gcs.sh              # Dataset/table creation, GCS artifact copy, and Dataflow API restart
│   ├── stream_sample_and_aggregations.sql     # Sample inspection and per-minute stream aggregation query
│   └── enroute_rides_timeseries.sql           # Custom query filtering rides with ride_status = 'enroute'
└── README.md                                  # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/setup_bigquery_and_gcs.sh`

```bash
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
```

### `src/stream_sample_and_aggregations.sql`

```sql
-- 1. Sample streaming records loaded into BigQuery
SELECT *
FROM taxirides.realtime
LIMIT 10;

-- 2. Calculate per-minute aggregations on the stream for reporting
WITH streaming_data AS (
  SELECT
    timestamp,
    TIMESTAMP_TRUNC(timestamp, HOUR, 'UTC') AS hour,
    TIMESTAMP_TRUNC(timestamp, MINUTE, 'UTC') AS minute,
    TIMESTAMP_TRUNC(timestamp, SECOND, 'UTC') AS second,
    ride_id,
    latitude,
    longitude,
    meter_reading,
    ride_status,
    passenger_count
  FROM taxirides.realtime
  ORDER BY timestamp DESC
  LIMIT 1000
)
SELECT
  ROW_NUMBER() OVER() AS dashboard_sort,
  minute,
  COUNT(DISTINCT ride_id) AS total_rides,
  SUM(meter_reading) AS total_revenue,
  SUM(passenger_count) AS total_passengers
FROM streaming_data
GROUP BY minute, timestamp;
```

### `src/enroute_rides_timeseries.sql`

```sql
-- Filter rides currently enroute for time-series visualization
SELECT *
FROM taxirides.realtime
WHERE ride_status = 'enroute';
```

---

## Step-by-Step Execution & Verification Evidence

### Lab Setup & BigQuery Table Creation (Task 1)

1. **Lab Initialization:** Started **Creating a Streaming Data Pipeline for a Real-Time Dashboard with Dataflow** (`ID: CBL023`) and retrieved lab credentials (`Project ID: qwiklabs-gcp-02-fc9666fad0b5`, `Region: europe-west1`).
   ![Lab Overview and Credentials](screenshots/01_lab_overview_credentials.PNG)

2. **GCP Account Welcome:** Accepted the temporary student account notice (**I understand**).
   ![GCP Welcome Terms](screenshots/02_gcp_welcome_terms.PNG)

3. **GCP Console Overview:** Opened the Google Cloud Console for project `qwiklabs-gcp-02-fc9666fad0b5`.
   ![GCP Dashboard Overview](screenshots/03_gcp_dashboard_overview.PNG)

4. **Cloud Shell Authentication & Project Check:** Opened Cloud Shell and verified the active account (`student-01-d1db3b3397ed@qwiklabs.net`) and project (`qwiklabs-gcp-02-fc9666fad0b5`).
   ![Cloud Shell Auth and Project](screenshots/04_cloud_shell_auth_project.PNG)

5. **Creating `taxirides` Dataset via CLI:** Created the `taxirides` dataset in `europe-west1` using `bq --location=europe-west1 mk taxirides`.
   ![Create Dataset CLI](screenshots/05_bq_create_dataset_cli.PNG)

6. **Creating `taxirides.realtime` Partitioned Table via CLI:** Created `taxirides.realtime` with `--time_partitioning_field timestamp` and the taxi ride schema.
   ![Create Table CLI](screenshots/06_bq_create_table_cli.PNG)

7. **Navigating to BigQuery Console:** Opened BigQuery from the navigation menu to inspect and verify the UI workflow.
   ![BigQuery Console Navigation](screenshots/07_bq_console_navigation.PNG)

8. **BigQuery Studio Welcome Dialog:** Dismissed the initial BigQuery welcome prompt.
   ![BigQuery Welcome Dialog](screenshots/08_bq_welcome_dialog.PNG)

9. **Explorer Create Dataset Option:** Opened the project action menu in the BigQuery Explorer pane.
   ![BigQuery Create Dataset UI Menu](screenshots/09_bq_create_dataset_ui_menu.PNG)

10. **Create Dataset Form in UI:** Configured dataset ID `taxirides` and data location `europe-west1 (Belgium)` in the UI.
    ![BigQuery Create Dataset UI Form](screenshots/10_bq_create_dataset_ui_form.PNG)

11. **Opening Dataset Actions:** Selected **Open** on the `taxirides` dataset in the Explorer pane.
    ![BigQuery Dataset Open Menu](screenshots/11_bq_dataset_open_menu.PNG)

12. **Dataset Overview & Create Table:** Viewed the `taxirides` dataset tab and clicked **Create Table**.
    ![BigQuery Dataset Overview](screenshots/12_bq_dataset_overview.PNG)

13. **Defining Table Schema in Text Mode:** Entered the `realtime` table schema fields using **Edit as text**.
    ![BigQuery Create Table Schema UI](screenshots/13_bq_create_table_schema_ui.PNG)

14. **Configuring Timestamp Partitioning in UI:** Selected **Partition by field** on `timestamp` in the table creation settings.
    ![BigQuery Create Table Partition UI](screenshots/14_bq_create_table_partition_ui.PNG)

---

### Staging Artifacts & Launching Dataflow Pipeline (Tasks 2–3)

15. **Copying Lab Artifacts to Cloud Storage:** Copied `schema.json`, `transform.js`, and `rt_taxidata.csv` from `gs://cloud-training/bdml/taxisrcdata/` into `gs://qwiklabs-gcp-02-fc9666fad0b5-bucket/tmp/`.
    ![GCS Copy Artifacts CLI](screenshots/15_gcs_copy_artifacts_cli.PNG)

16. **Restarting Dataflow API:** Disabled and re-enabled `dataflow.googleapis.com` in Cloud Shell.
    ![Dataflow API Restart CLI](screenshots/16_dataflow_api_restart_cli.PNG)

17. **Opening All Products Menu:** Opened the navigation menu to locate Dataflow under **Analytics**.
    ![GCP Menu View All Products](screenshots/17_gcp_menu_view_all_products.PNG)

18. **Selecting Dataflow under Analytics:** Navigated to **Analytics → Dataflow** from the products list.
    ![GCP Products Analytics Dataflow](screenshots/18_gcp_products_analytics_dataflow.PNG)

19. **Dataflow Jobs Dashboard:** Opened the Dataflow **Jobs** page.
    ![Dataflow Jobs Dashboard](screenshots/19_dataflow_jobs_dashboard.PNG)

20. **Starting Template Job Creation:** Highlighted **Create Job From Template** on the Dataflow **Jobs** screen.
    ![Dataflow Jobs Create From Template](screenshots/20_dataflow_jobs_create_from_template.PNG)

21. **Job Name, Region & Streaming Template:** Named the job `streaming-taxi-pipeline`, selected `europe-west1 (Belgium)`, and chose **Cloud Storage Text to BigQuery (Stream)**.
    ![Dataflow Template Job Name and Region](screenshots/21_dataflow_template_job_name_region.PNG)

22. **Source, Target & Required Parameters:** Configured input file `gs://qwiklabs-gcp-02-fc9666fad0b5-bucket/tmp/rt_taxidata.csv`, output table `qwiklabs-gcp-02-fc9666fad0b5:taxirides.realtime`, schema `gs://qwiklabs-gcp-02-fc9666fad0b5-bucket/tmp/schema.json`, and temporary directory `gs://qwiklabs-gcp-02-fc9666fad0b5-bucket/tmp`.
    ![Dataflow Template Source and Target Params](screenshots/22_dataflow_template_source_target_params.PNG)

23. **Worker Count Configuration:** Set **Number of Workers** to `1` and **Max workers** to `2`.
    ![Dataflow Template Workers Config](screenshots/23_dataflow_template_workers_config.PNG)

24. **Disabling Default Machine Type:** Unchecked **Use default machine type** to specify custom compute resources.
    ![Dataflow Template Disable Default Machine](screenshots/24_dataflow_template_disable_default_machine.PNG)

25. **Selecting `e2-medium` Machine Type:** Chose **General purpose**, series **E2**, and machine type **e2-medium**.
    ![Dataflow Template Machine Type e2-medium](screenshots/25_dataflow_template_machine_type_e2_medium.PNG)

26. **Running the Dataflow Job:** Clicked **Run job** to submit `streaming-taxi-pipeline`.
    ![Dataflow Template Run Job](screenshots/26_dataflow_template_run_job.PNG)

27. **Job Queued Status:** Viewed `streaming-taxi-pipeline` in `europe-west1` initially in **Queued** status.
    ![Dataflow Job Queued Status](screenshots/27_dataflow_job_queued_status.PNG)

---

### Analyzing Stream Data, Stopping Job & Building Dashboards (Tasks 4–8)

28. **Querying Sample Rows in BigQuery:** Executed `SELECT * FROM taxirides.realtime LIMIT 10` and verified incoming taxi ride records (`ride_id`, `timestamp`, `meter_reading`, `ride_status`, etc.).
    ![BigQuery Select Realtime Sample](screenshots/28_bq_select_realtime_sample.PNG)

29. **Per-Minute Aggregations Query:** Executed the CTE and window function query (`dashboard_sort`, `minute`, `total_rides`, `total_revenue`, `total_passengers`) and opened the **Save** menu.
    ![BigQuery Aggregation Query Results](screenshots/29_bq_aggregation_query_results.PNG)

30. **Selecting Query Storage Region:** Selected `europe-west1 (Belgium)` to store the saved query assets.
    ![BigQuery Save Query Region Select](screenshots/30_bq_save_query_region_select.PNG)

31. **Saving the Query:** Opened the **Save query** dialog to name and save the reporting query.
    ![BigQuery Save Query Dialog](screenshots/31_bq_save_query_dialog.PNG)

32. **Returning to Dataflow:** Navigated back to **Dataflow** under **Analytics** to monitor and stop the running job.
    ![GCP Products Analytics Dataflow Return](screenshots/32_gcp_products_analytics_dataflow_return.PNG)

33. **Pipeline Running in Jobs List:** Confirmed `streaming-taxi-pipeline` in **Running** state.
    ![Dataflow Job Running List](screenshots/33_dataflow_job_running_list.PNG)

34. **Pipeline Job Graph Running:** Inspected the active streaming graph (`ReadFromSource`, `TextIO.Read`, `ConvertTo...`, `ApplyUDFTransformation`).
    ![Dataflow Job Graph Running](screenshots/34_dataflow_job_graph_running.PNG)

35. **Stopping the Dataflow Job:** Clicked **Stop** and selected **Cancel** in the **Stop job** dialog.
    ![Dataflow Stop Job Cancel Dialog](screenshots/35_dataflow_stop_job_cancel_dialog.PNG)

36. **Job Canceling State:** Confirmed the job transitioned to **Canceling...** to release pipeline resources.
    ![Dataflow Job Canceling Status](screenshots/36_dataflow_job_canceling_status.PNG)

37. **Saved Query in BigQuery Explorer:** Located the saved query under **Queries** in the BigQuery Explorer pane.
    ![BigQuery Saved Query Explorer](screenshots/37_bq_saved_query_explorer.PNG)

38. **Opening Query Results in Data Studio:** Ran the saved query and selected **Open in → Data Studio**.
    ![BigQuery Open in Data Studio](screenshots/38_bq_open_in_data_studio.PNG)

39. **Reviewing Data Access in Data Studio:** Acknowledged the BigQuery custom SQL data source credentials prompt.
    ![Looker Studio Review Data Access](screenshots/39_looker_studio_review_data_access.PNG)

40. **Data Studio Welcome Screen:** Clicked **Get started** on the Data Studio onboarding modal.
    ![Looker Studio Welcome Get Started](screenshots/40_looker_studio_welcome_get_started.PNG)

41. **Completing Account Setup:** Entered country (`Spain`) and company (`None`), accepted terms, and clicked **Continue**.
    ![Looker Studio Account Setup](screenshots/41_looker_studio_account_setup.PNG)

42. **Selecting Combo Chart Type:** Opened **Chart types** and selected the combo chart visualization.
    ![Looker Studio Select Combo Chart](screenshots/42_looker_studio_select_combo_chart.PNG)

43. **Removing `minute (Date)` Range Dimension:** Removed `minute (Date)` from **Date range dimension**.
    ![Looker Studio Remove Date Range Minute](screenshots/43_looker_studio_remove_date_range_minute.PNG)

44. **Assigning `dashboard_sort` as Date Range Dimension:** Set `dashboard_sort` as the date range dimension.
    ![Looker Studio Date Range dashboard_sort](screenshots/44_looker_studio_date_range_dashboard_sort.PNG)

45. **Configuring X-Axis Dimension:** Set `dashboard_sort` as the X-axis dimension.
    ![Looker Studio Dimension X Axis](screenshots/45_looker_studio_dimension_x_axis.PNG)

46. **Adding `total_rides` Metric:** Configured `total_rides` as a metric on the chart.
    ![Looker Studio Metric total_rides](screenshots/46_looker_studio_metric_total_rides.PNG)

47. **Adding `total_passengers` Metric:** Configured `total_passengers` alongside `total_rides`.
    ![Looker Studio Metric total_passengers](screenshots/47_looker_studio_metric_total_passengers.PNG)

48. **Adding `total_revenue` Metric:** Added `total_revenue` to display all three per-minute metrics.
    ![Looker Studio Metric total_revenue](screenshots/48_looker_studio_metric_total_revenue.PNG)

49. **Sorting Ascending by `dashboard_sort`:** Configured **Sort** by `dashboard_sort` in **Ascending** order.
    ![Looker Studio Sort Ascending](screenshots/49_looker_studio_sort_ascending.PNG)

50. **Combo Chart Ready to Save & Share:** Verified the configured combo chart and highlighted **Save and share**.
    ![Looker Studio Combo Chart Ready Save](screenshots/50_looker_studio_combo_chart_ready_save.PNG)

51. **Creating a Blank Report for Time Series:** Clicked **Create → Report** to start a new report for `enroute` rides.
    ![Looker Studio Home Create Report](screenshots/51_looker_studio_home_create_report.PNG)

52. **Connecting BigQuery Data Source:** Selected **BigQuery** in the **Add data to report** window.
    ![Looker Studio Add Data BigQuery](screenshots/52_looker_studio_add_data_bigquery.PNG)

53. **Choosing Custom Query & Project:** Selected **CUSTOM QUERY** and billing project `qwiklabs-gcp-02-fc9666fad0b5`.
    ![Looker Studio Custom Query Project](screenshots/53_looker_studio_custom_query_project.PNG)

54. **Entering `enroute` Custom Query:** Entered `SELECT * FROM taxirides.realtime WHERE ride_status='enroute'` and clicked **Add**.
    ![Looker Studio Enter Custom Query enroute](screenshots/54_looker_studio_enter_custom_query_enroute.PNG)

55. **Adding Data Source to Report:** Confirmed adding the BigQuery custom SQL data source via **ADD TO REPORT**.
    ![Looker Studio Confirm Add to Report](screenshots/55_looker_studio_confirm_add_to_report.PNG)

56. **Opening Add Calculated Field Menu:** Opened **Add a field → Add calculated field** from the Data pane.
    ![Looker Studio Add Calculated Field Menu](screenshots/56_looker_studio_add_calculated_field_menu.PNG)

57. **Navigating to All Fields:** Selected **All Fields** in the calculated field editor.
    ![Looker Studio Calculated Field All Fields](screenshots/57_looker_studio_calculated_field_all_fields.PNG)

58. **Inspecting `timestamp` Field Type:** Located `timestamp` (`Date & Time`) in the field list.
    ![Looker Studio Fields timestamp Type](screenshots/58_looker_studio_fields_timestamp_type.PNG)

59. **Selecting `Date Hour Minute` Type:** Changed the `timestamp` type to **Date & Time → Date Hour Minute**.
    ![Looker Studio Select Date Hour Minute](screenshots/59_looker_studio_select_date_hour_minute.PNG)

60. **Confirming Timestamp Granularity Change:** Clicked **CONTINUE** to convert `timestamp` to `Date Hour Minute (YYYYMMDDhhmm)`.
    ![Looker Studio Confirm Timestamp Format](screenshots/60_looker_studio_confirm_timestamp_format.png)

61. **Applying `Date Hour Minute` Schema Change:** Verified `Date Hour Minute` on `timestamp` and clicked **Done**.
    ![Looker Studio Timestamp Date Hour Minute Done](screenshots/61_looker_studio_timestamp_date_hour_minute_done.png)

62. **Opening Add a Chart Menu:** Clicked **Add a chart** on the blank report canvas.
    ![Looker Studio Canvas Add a Chart](screenshots/62_looker_studio_canvas_add_chart.png)

63. **Selecting Time Series Chart:** Chose **Time series** from the chart menu.
    ![Looker Studio Select Time Series Chart](screenshots/63_looker_studio_select_time_series_chart.png)

64. **Placing Time Series Chart & X-Axis:** Positioned the time-series chart in the bottom-left area with `timestamp` on the X-axis.
    ![Looker Studio Time Series Positioned X Axis](screenshots/64_looker_studio_time_series_positioned_x_axis.png)

65. **Verifying `Date Hour Minute` Dimension Type:** Confirmed `timestamp` uses **Date Hour Minute** in the chart dimension settings.
    ![Looker Studio Time Series Dimension Format](screenshots/65_looker_studio_time_series_dimension_format.png)

66. **Setting `meter_reading` as Y-Axis Metric:** Updated the chart metric to `meter_reading` to track meter values over time for `enroute` rides.
    ![Looker Studio Time Series Metric meter_reading](screenshots/66_looker_studio_time_series_metric_meter_reading.png)

67. **Lab Completion:** Completed **Creating a Streaming Data Pipeline for a Real-Time Dashboard with Dataflow** (`ID: CBL023`) and clicked **End**.
    ![Lab CBL023 Completed End Lab](screenshots/67_lab_cbl023_completed_end_lab.png)
