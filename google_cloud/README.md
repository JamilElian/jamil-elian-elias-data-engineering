# Google Cloud Platform (GCP) Data Engineering Labs

Welcome! This directory contains hands-on labs, cloud architectures, and data engineering workflows built on Google Cloud Platform (GCP), organized by specialization track and course.

---

## Tech Stack & Cloud Services

* **Data Warehousing, Analytics, ML & CDC:** BigQuery (Console UI, `bq` CLI, GoogleSQL, Standard SQL, DDL / CTEs, Time-Partitioned Tables, BigLake, Lakehouse Tables, Federated Queries via `EXTERNAL_QUERY`, BigQuery ML, Vector Search, `ML.GENERATE_EMBEDDING`, IVF Vector Indexes, Dataplex, Data Catalog Policy Tags), Dataform (SQLX Workflows, Views, Tables, Dependency `${ref(...)}`), Datastream (CDC Replication, Connection Profiles, Streams).
* **Streaming & Data Processing:** Dataflow (Job Builder, Apache Beam YAML / Python 3.11 SDK, Streaming Templates, JavaScript UDFs), Managed Service for Apache Spark (Serverless Dataproc Runtime 2.2).
* **AI & Machine Learning:** Vertex AI / Agent Platform remote models (`text-embedding-005`), BigQuery ML.
* **Compute & Serverless:** Compute Engine, Cloud Run, Cloud Run Functions (2nd gen, Node.js, Eventarc triggers), Google Cloud Marketplace, Infrastructure Manager, Cloud Shell (`gcloud` CLI).
* **Storage & Managed Databases:** Cloud Storage (`gcloud storage` / `gsutil`, Uniform bucket-level access), AlloyDB for PostgreSQL, Cloud SQL for MySQL 8.4, Cloud SQL for PostgreSQL 14 (`pgoutput` logical replication).
* **Messaging & Event Routing:** Pub/Sub, Eventarc, Cloud Logging.
* **Visualization & BI:** Looker Studio / Data Studio (Combo Charts, Time Series Charts, Table Charts, BigQuery Custom SQL Connection), Google Sheets (Connected Sheets).
* **Big Data & File Formats:** Apache Spark / PySpark (`spark_batch` Templates), Apache Iceberg, Apache Avro, Apache Parquet, CSV.
* **Containers & CI/CD:** Docker, Artifact Registry, Cloud Build, Node.js / Express.
* **Networking & Security:** VPC Networks (Auto/Custom Mode), Private Google Access, Cloud NAT, External IP Routing, VPC Firewall Rules, Cloud SQL Authorized Networks, IP Allowlisting, Cloud IAM, Object ACLs.
* **Application Stack:** Linux (Ubuntu / Debian 12 Bookworm), Apache HTTP Server, MySQL, PostgreSQL, PHP (PDO).

---

## Repository Structure

```text
google_cloud/
├── bigquery_for_data_analysts/
│   ├── connected_sheets:_qwik_start/
│   ├── create_and_execute_a_sql_workflow_in_dataform/
│   ├── creating_permanent_tables_and_access-controlled_views_in_bigquery/
│   ├── explore_and_create_reports_with_data_studio/
│   ├── exploring_an_ecommerce_dataset_using_sql_in_google_bigquery/
│   ├── ingesting_new_datasets_into_bigquery/
│   ├── troubleshooting_and_solving_data_join_pitfalls/
│   └── troubleshooting_common_sql_errors_with_bigquery/
├── data_engineering_on_google_cloud/
│   ├── Module_1/
│   │   ├── create_and_execute_a_sql_workflow_in_dataform/
│   │   ├── creating_a_streaming_data_pipeline_for_a_real_time_dashboard_with_dataflow/
│   │   ├── datastream_postgresql_replication_to_bigquery/
│   │   ├── lab_1/
│   │   ├── lakehouse_qwik_start/
│   │   ├── loading_data_into_bigquery/
│   │   ├── use_cloud_run_functions_to_load_bigquery/
│   │   └── use_managed_spark_to_load_bigquery/
│   ├── Module_2/
│   │   ├── federated_query_with_bigquery/
│   │   ├── getting_started_with_bigquery_ml/
│   │   ├── perform_vector_search_with_bigquery/
│   │   └── querying_external_data_and_iceberg_tables/
│   └── Module_3/
│       └── build_a_simple_batch_pipeline_with_dataflow_job_builder/
├── google_cloud_fundamentals_core_infrastructure/
│   ├── get_started_with_virtual_private_cloud_netowrking_and_compute_engine/
│   ├── google_cloud_fundamentals/
│   │   ├── getting_started_with_cloud_marketplace/
│   │   └── getting_started_with_cloud_storage_and_cloud_sql/
│   └── hello_cloud_run/
├── introduction_to_data_engineering_on_google_cloud/
│   ├── create_and_execute_a_sql_workflow_in_dataform/
│   ├── creating_a_streaming_data_pipeline_for_a_real_time_dashboard_with_dataflow/
│   ├── datastream_postgresql_replication_to_bigquery/
│   ├── lakehouse_quick_start/
│   ├── loading_data_into_bigquery/
│   ├── use_cloud_run_functions_to_load_bigquery/
│   └── use_managed_spark_to_load_bigquery/
└── README.md
```

---

## Labs Summary

### BigQuery for Data Analysts (`bigquery_for_data_analysts/`)

* **Connected Sheets: Qwik Start** (`bigquery_for_data_analysts/connected_sheets:_qwik_start/`) — Connected Google Sheets to `bigquery-public-data.chicago_taxi_trips.taxi_trips` (`212M` Rows), computed `=COUNTUNIQUE(taxi_trips!company)` (`170`), `=COUNTIF(taxi_trips!tips,">0")` (`80,888,349`), `=COUNTIF(taxi_trips!fare,">0")` (`211,973,258`), and tip ratio `=D1/E1` (`0.3815969513`), built pie charts (`Sum` and `Count` of `fare` by `payment_type`) and a monthly line chart filtered to `Text contains "mobile"`, created a `Hour` x `Day of the week` pivot table (`COUNTA` and `AVERAGE` of `fare` with conditional color scale on `B3:H26`), extracted `25,000` rows (`trip_start_timestamp`, `fare`, `tips`, `tolls` ordered `DESC`), added calculated column `tip_percentage` (`=IF(fare>0,tips/fare*100,0)`), and configured `Refresh all` and `Scheduled refresh` (`1` hour), finishing with `Score: 100 / 100`.
* **Create and Execute a SQL Workflow in Dataform** (`bigquery_for_data_analysts/create_and_execute_a_sql_workflow_in_dataform/`) — Created `quickstart-repository` in `europe-west4` and initialized `quickstart-workspace`, authored `definitions/quickstart-source.sqlx` (`view`) and `definitions/quickstart-table.sqlx` (`table` aggregating `SUM(count)` via `${ref("quickstart-source")}`), granted *BigQuery Job User*, *BigQuery Data Editor*, and *BigQuery Data Viewer* roles to the Dataform service account (`service-946104966889@gcp-sa-dataform.iam.gserviceaccount.com`), executed the workflow into the `dataform` dataset, and inspected execution details and logs in Executions, finishing with `Score: 80 / 80`.
* **Creating Permanent Tables and Access-Controlled Views in BigQuery** (`bigquery_for_data_analysts/creating_permanent_tables_and_access-controlled_views_in_bigquery/`) — Created the `ecommerce` dataset in project `qwiklabs-gcp-01-e440cdbc2a52`, diagnosed and resolved `CREATE OR REPLACE TABLE` schema, positional matching, and `NOT NULL` errors, materialized `ecommerce.revenue_transactions_20170801` (`97` deduplicated transactions with `CAST(visitId AS STRING)` and `totalTransactionRevenue / 1000000`), and created/updated `vw_latest_transactions` and `vw_large_transactions` using `OPTIONS` (`description`, `labels`, and `90`-day `expiration_timestamp`), `STRING_AGG`, and `SESSION_USER()` / `REGEXP_EXTRACT` domain filtering (`qwiklabs.net`), finishing with `Score: 100 / 100`.
* **Explore and Create Reports with Data Studio** (`bigquery_for_data_analysts/explore_and_create_reports_with_data_studio/`) — Authorized Data Studio API and connected a new report to `data-to-insights.ecommerce.sales_report` (`454` rows) via BigQuery Shared Projects, formatted `ratio` as `Percent`, renamed the report to *Ecommerce Product Operations Report* with a `32px` *Product Inventory Watchlist* heading, built a custom table (`name`, `productSKU`, `stockLevel`, `ratio`, `restockingLeadTime`, and `total_ordered`) sorted by `ratio` descending with `Wrap text` enabled, and verified the final layout in `View` mode, finishing with `Score: 100 / 100`.
* **Exploring an Ecommerce Dataset using SQL in Google BigQuery** (`bigquery_for_data_analysts/exploring_an_ecommerce_dataset_using_sql_in_google_bigquery/`) — Queried the `data-to-insights.ecommerce` public project in BigQuery, inspected `all_sessions_raw` (`17,136` rows, `5.44 MB`) across Schema, Details, and Preview tabs, identified `835` duplicate record groups across all columns (`GROUP BY * HAVING dup_count > 1`), verified zero duplicates on key columns in `all_sessions`, executed analytical queries (`SUM` product views, `SUM` unique visitors, channel breakdowns, `SUM` distinct product names), top-viewed products with `type = 'PAGE'`, deduplicated per-visitor views via CTE, orders, units ordered, and `avg_per_order`, and solved SQL challenges covering near-visitor conversion rates (`1.01%` overall), checkout funnel steps (`STEP` labels and `hits` sort for purchase rate), and high-quality abandoned carts (`ecommerce:26890360.706` sessions), finishing with `Score: 100 / 100`.
* **Ingesting New Datasets into BigQuery** (`bigquery_for_data_analysts/ingesting_new_datasets_into_bigquery/`) — Created dataset `ecommerce`, uploaded local `products.csv` (`1,090` rows) with schema auto-detection, queried top `stockLevel` items (`22 oz Water Bottle` with `19,678` units), ingested `spls/gsp411/exports/products.csv` from Cloud Storage by resolving an `Already Exists` error with `Overwrite table`, evaluated restocking lead-time and turnover ratios (`SAFE_DIVIDE(orderedQuantity, stockLevel) >= .8`, highlighting `Cam Indoor Security Camera - USA` with `42` days), exported results to Google Sheets, created external table `ecommerce.products_comments` (`Header rows to skip: 1`), and verified live updates in SQL queries.
* **Troubleshooting and Solving Data Join Pitfalls** (`bigquery_for_data_analysts/troubleshooting_and_solving_data_join_pitfalls/`) — Diagnosed and resolved join pitfalls across `ecommerce.all_sessions_raw` and `ecommerce.products`, finishing with `Score: 100 / 100`.
* **Troubleshooting Common SQL Errors with BigQuery** (`bigquery_for_data_analysts/troubleshooting_common_sql_errors_with_bigquery/`) — Pinned `data-to-insights` in BigQuery Explorer and resolved syntax and query-logic errors over `ecommerce.rev_transactions`, including empty `SELECT` lists, legacy SQL brackets, missing commas/aliases, `COUNT(DISTINCT fullVisitorId)` with `GROUP BY` (`19,981` unique visitors for `Checkout Confirmation`), city metrics (`Mountain View` leading known cities with `2,986` distinct visitors), `HAVING avg_products_ordered > 20` (`Jakarta` with `~36.29`), and top 5 categories by `COUNT(DISTINCT hits_product_v2ProductName)` (`(not set)` leading with `387`), finishing with `Score: 100 / 100`.

### Data Engineering on Google Cloud (`data_engineering_on_google_cloud/`)

#### Module 1 (`data_engineering_on_google_cloud/Module_1/`)

* **Create and Execute a SQL Workflow in Dataform** (`data_engineering_on_google_cloud/Module_1/create_and_execute_a_sql_workflow_in_dataform/`) — Created a Dataform repository (`quickstart-repository`) and development workspace (`quickstart-workspace`) in `us-central1`, authored modular SQLX definitions (`quickstart_source` view and `quickstart_table` materialized table using `${ref(...)}` dependency resolution), granted BigQuery IAM permissions to the Dataform service account, and executed the workflow into BigQuery.
* **Creating a Streaming Data Pipeline for a Real-Time Dashboard with Dataflow** (`data_engineering_on_google_cloud/Module_1/creating_a_streaming_data_pipeline_for_a_real_time_dashboard_with_dataflow/`) — Created the `taxirides` dataset and `DAY`-partitioned `realtime_table` table in BigQuery, staged `schema.json`, `transform.js`, and `ny_taxirides.csv` in Cloud Storage, launched the `Pub/Sub_to_BigQuery` Dataflow streaming template job (`from storage text to bigquery`) with the JavaScript UDF on `n1-standard-1` workers, computed per-minute aggregations (`COUNT`, `MAX`, `MAX_passengers`) with `SUMMARY_VIEW`, stopped the pipeline (`Drain`), and built real-time combo and time-series charts (`data_flow_rides`) in Data Studio / Looker Studio.
* **Datastream: PostgreSQL Replication to BigQuery** (`data_engineering_on_google_cloud/Module_1/datastream_postgresql_replication_to_bigquery/`) — Configured CDC replication from Cloud SQL for PostgreSQL 14 into BigQuery using Datastream connection profiles, IP allowlisting, publications, and a continuous `pgoutput` replication stream (`GSP1052`).
* **BigQuery Data Quality, Curated DDL & Metadata Inspection (`lab_1`)** (`data_engineering_on_google_cloud/Module_1/lab_1/`) — Audited `nyctaxi.2018trips` (`625.75 KB`) with `COUNTIF` to detect `155` records with `trip_distance <= 0`, `20` records with `fare_amount <= 0`, and `0` out-of-2018 dates, materialized a curated and deduplicated table `nyctaxi.january_trips_clean` (`1,509` rows, `194,661` logical bytes) using `CREATE OR REPLACE TABLE` and `QUALIFY ROW_NUMBER()` with `CAST(... AS NUMERIC)` partitioning, inspected the 17-column schema via `bq show nyctaxi.january_trips_clean`, and documented production edge cases around `--noreplace`, year-agnostic `EXTRACT(Month ...)` filters, and `--autodetect`.
* **Lakehouse Quick Start** (`data_engineering_on_google_cloud/Module_1/lakehouse_qwik_start/`) — Configured a Cloud Resource connection (`us.lakehouse_connection`), built a unified lakehouse over external CSV/Parquet files and native BigQuery tables using BigLake and `EXTERNAL_QUERY`, organized assets under a Dataplex Lake (`lakehouse`), and enforced column-level access control using Data Catalog Policy Tags (`Sensitive` data taxonomy).
* **Loading data into BigQuery** (`data_engineering_on_google_cloud/Module_1/loading_data_into_bigquery/`) — Created dataset `nyctaxi` in BigQuery, uploaded a local CSV subset of 2018 NYC yellow taxi trips into `nyctaxi.2018trips` (`10,018` rows, top `fare_amount` of `300`), appended a second subset from Cloud Storage (`gs://cloud-training/OCBL013/nyc_tlc_yellow_trips_2018_subset_2.csv`) via `bq load --source_format=CSV --autodetect --noreplace` (`20,024` total rows), and materialized `nyctaxi.january_trips` (`EXTRACT(Month FROM pickup_datetime)=1`) to query the longest January trip (`trip_distance = 28.04`), finishing with `Score: 40 / 40`.
* **Use Cloud Run Functions to Load BigQuery** (`data_engineering_on_google_cloud/Module_1/use_cloud_run_functions_to_load_bigquery/`) — Configured Eventarc and Pub/Sub IAM permissions (`roles/eventarc.eventReceiver` and `roles/pubsub.publisher`), created a staging Cloud Storage bucket and BigQuery dataset (`sensors`), deployed a 2nd-gen Node.js (`nodejs20`) Cloud Run function (`sensorRecordsTrigger`) triggered by `google.storage.object.finalize`, uploaded `sensor_records.csv` to automatically load `sensors.records` (`10` records) with schema auto-detection, and verified row count via `bq query` and Cloud Logging (`Count: 100 / 100`).
* **Use Managed Spark to Load BigQuery** (`data_engineering_on_google_cloud/Module_1/use_managed_spark_to_load_bigquery/`) — Enabled VPC Private Google Access on the `default` regional network (`us-central1`), staged a PySpark ingestion script and `campaign.avro` in Cloud Storage, packaged open-source Dataproc templates into a Python `.egg` distribution, and submitted a serverless Managed Spark `BATCH` job (`gcloud dataproc batches submit pyspark`) to load `campaign.avro` into BigQuery (`sensors.campaign`) with automatic schema inference.

#### Module 2 (`data_engineering_on_google_cloud/Module_2/`)

* **Federated query with BigQuery** (`data_engineering_on_google_cloud/Module_2/federated_query_with_bigquery/`) — Created an external BigQuery connection (`AlloyDB-weblog` in `us-east4`) to AlloyDB for PostgreSQL (`cymbal-cluster/instances/cymbal-instance`), granted the connection service account **AlloyDB Client** and **BigQuery Connection User** IAM roles, queried live `web_log` records via `EXTERNAL_QUERY`, and executed a federated `INNER JOIN` with native BigQuery table `customers.customer_details`, finishing with `Score: 100 / 100`.
* **Getting Started with BigQuery ML** (`data_engineering_on_google_cloud/Module_2/getting_started_with_bigquery_ml/`) — Built, evaluated, and generated predictions with a BigQuery ML model (`GSP247`) directly inside BigQuery using SQL.
* **Perform Vector Search with BigQuery** (`data_engineering_on_google_cloud/Module_2/perform_vector_search_with_bigquery/`) — Created a remote embedding model (`bqml_lab.embedding_model`, endpoint `text-embedding-005`) via `DEFAULT` connection, generated and materialized `bqml_lab.embeddings` from up to `5,000` patent records in `bqml_lab.patent_data` using `ML.GENERATE_EMBEDDING`, created an `IVF` vector index (`my_index`, `COSINE`, `num_lists: 100`), verified index status (`ACTIVE`) via `INFORMATION_SCHEMA.VECTOR_INDEXES`, and executed semantic similarity search with `VECTOR_SEARCH` (`"improving online shopper search results"`, `top_k => 5`, `fraction_lists_to_search: 0.01`), finishing with `Score: 100 / 100`.
* **Querying external data and Iceberg tables** (`data_engineering_on_google_cloud/Module_2/querying_external_data_and_iceberg_tables/`) — Created a Cloud Resource connection (`gcs-bucket-qwiklabs-gcp-04-196420d89a05_eds` in `europe-west1`) and an external Lakehouse table (`cymbal_lake.web_log`) over CSV data in Cloud Storage, switched the destination bucket to **Uniform** access control, granted **Storage Object User** to the connection service account, created and loaded an Apache Iceberg table (`cymbal_lake.iceberg_web_log`), and joined it with native BigQuery table `customers.customer_details`, finishing with `Score: 100 / 100`.

#### Module 3 (`data_engineering_on_google_cloud/Module_3/`)

* **Build a Simple Batch Pipeline with Dataflow Job Builder** (`data_engineering_on_google_cloud/Module_3/build_a_simple_batch_pipeline_with_dataflow_job_builder/`) — Verified pre-provisioned Cloud Storage buckets (`input-bucket` and `staging-bucket`) in `us-west4`, previewed `source/loan_applications.csv` (`1,000` records), created the `loan_data` BigQuery dataset, built and launched the batch job `filter-approved-loans` (`Apache Beam Python 3.11 SDK 2.78.0`, `e2-standard-2`, `dataflow-subnet`) using Dataflow job builder with a Python filter transform (`status == 'Approved'`), monitored DAG element metrics (`1,000` read → `330` filtered → `330` written) until `Succeeded`, and verified the auto-detected 7-column schema, `total_records = 330`, and `Approved` status values in `loan_data.approved_loans` (`OCBL474`), finishing with `Score: 100 / 100`.

### Google Cloud Fundamentals: Core Infrastructure (`google_cloud_fundamentals_core_infrastructure/`)

* **Get Started with Virtual Private Cloud Networking and Compute Engine** (`google_cloud_fundamentals_core_infrastructure/get_started_with_virtual_private_cloud_netowrking_and_compute_engine/`) — Inspected and deleted the default VPC network to demonstrate Compute Engine network dependencies, built an auto-mode VPC (`managementnet`), deployed VMs across `us-central1` and `us-east1`, and validated internal/external ICMP and SSH traffic behavior by progressively removing firewall rules (`icmp`, `rdp`, `ssh`).
* **Getting Started with Cloud Marketplace** (`google_cloud_fundamentals_core_infrastructure/google_cloud_fundamentals/getting_started_with_cloud_marketplace/`) — Provisioned and deployed a turnkey LAMP stack (Linux, Apache, MySQL, PHP, phpMyAdmin) on an `e2-medium` Compute Engine VM (`lamp-1-vm`) using Google Cloud Marketplace and Infrastructure Manager, verifying public HTTP connectivity via its external IP address.
* **Getting Started with Cloud Storage and Cloud SQL** (`google_cloud_fundamentals_core_infrastructure/google_cloud_fundamentals/getting_started_with_cloud_storage_and_cloud_sql/`) — Deployed a Debian 12 Compute Engine web server (`lamp-1-vm`) running Apache + PHP (fixing the initial startup script with `apt-get update` so Apache installed properly), hosted a publicly readable banner image in a multi-regional Cloud Storage bucket (`gs://`), provisioned a Cloud SQL for MySQL 8.4 instance (`mysql-db`) with an authorized CIDR network (`/32`), and integrated both services inside `index.php` via PHP PDO.
* **Hello Cloud Run** (`google_cloud_fundamentals_core_infrastructure/hello_cloud_run/`) — Built a stateless Node.js / Express HTTP service, containerized it with Cloud Build, pushed the image to Artifact Registry, tested it locally in Cloud Shell, deployed it publicly to Cloud Run, and cleaned up all deployed artifacts.

### Introduction to Data Engineering on Google Cloud (`introduction_to_data_engineering_on_google_cloud/`)

* **Create and Execute a SQL Workflow in Dataform** (`introduction_to_data_engineering_on_google_cloud/create_and_execute_a_sql_workflow_in_dataform/`) — Created a Dataform repository (`quickstart-repository`) and development workspace (`quickstart-workspace`) in `us-central1`, authored modular SQLX definitions (`quickstart_source` view and `quickstart_table` materialized table using `${ref(...)}` dependency resolution), granted BigQuery IAM permissions to the Dataform service account, and executed the workflow into BigQuery.
* **Creating a Streaming Data Pipeline for a Real-Time Dashboard with Dataflow** (`introduction_to_data_engineering_on_google_cloud/creating_a_streaming_data_pipeline_for_a_real_time_dashboard_with_dataflow/`) — Created the `taxirides` dataset and `DAY`-partitioned `realtime_table` table in BigQuery, staged `schema.json`, `transform.js`, and `ny_taxirides.csv` in Cloud Storage, launched the `Pub/Sub_to_BigQuery` Dataflow streaming template job (`from storage text to bigquery`) with the JavaScript UDF on `n1-standard-1` workers, computed per-minute aggregations (`COUNT`, `MAX`, `MAX_passengers`) with `SUMMARY_VIEW`, stopped the pipeline (`Drain`), and built real-time combo and time-series charts (`data_flow_rides`) in Data Studio / Looker Studio.
* **Datastream PostgreSQL Replication to BigQuery** (`introduction_to_data_engineering_on_google_cloud/datastream_postgresql_replication_to_bigquery/`) — Provisioned a Cloud SQL for PostgreSQL 14 instance (`postgres-14`) with logical decoding enabled, configured a publication and `pgoutput` logical replication slot, set up Datastream source/destination connection profiles with regional IP allowlisting, launched a continuous CDC stream (`test_stream`) in Merge-scale mode, and verified both initial backfill and live `INSERT`, `UPDATE`, and `DELETE` changes in BigQuery.
* **Lakehouse Quick Start** (`introduction_to_data_engineering_on_google_cloud/lakehouse_quick_start/`) — Configured a Cloud Resource connection (`us.lakehouse_connection`), built a unified lakehouse over external CSV/Parquet files and native BigQuery tables using BigLake and `EXTERNAL_QUERY`, organized assets under a Dataplex Lake (`lakehouse`), and enforced column-level access control using Data Catalog Policy Tags (`Sensitive` data taxonomy).
* **Loading Data into BigQuery** (`introduction_to_data_engineering_on_google_cloud/loading_data_into_bigquery/`) — Created a BigQuery dataset (`nyctaxi`), ingested a local CSV subset of 2018 NYC Yellow Taxi trips (`10,000` rows) with schema auto-detection, appended a second subset from Cloud Storage using `bq load --source_format=CSV`, and materialized a filtered January subset (`nyctaxi.january_trips`) via GoogleSQL DDL (`CREATE TABLE AS SELECT`) to analyze fare and trip distance metrics.
* **Use Cloud Run Functions to Load BigQuery** (`introduction_to_data_engineering_on_google_cloud/use_cloud_run_functions_to_load_bigquery/`) — Configured Eventarc and Pub/Sub IAM permissions (`roles/eventarc.eventReceiver` and `roles/pubsub.publisher`), created a staging Cloud Storage bucket and BigQuery dataset (`sensors`), deployed a 2nd-gen Node.js (`nodejs20`) Cloud Run function (`sensorRecordsTrigger`) triggered by `google.storage.object.finalize`, uploaded `sensor_records.csv` to automatically load `sensors.records` (`10` records) with schema auto-detection, and verified row count via `bq query` and Cloud Logging (`Count: 100 / 100`).
* **Use Managed Spark to Load BigQuery** (`introduction_to_data_engineering_on_google_cloud/use_managed_spark_to_load_bigquery/`) — Enabled VPC Private Google Access on the `default` regional network (`us-central1`), staged a PySpark ingestion script and `campaign.avro` in Cloud Storage, packaged open-source Dataproc templates into a Python `.egg` distribution, and submitted a serverless Managed Spark `BATCH` job (`gcloud dataproc batches submit pyspark`) to load `campaign.avro` into BigQuery (`sensors.campaign`) with automatic schema inference.
