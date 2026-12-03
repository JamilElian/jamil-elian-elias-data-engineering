# Google Cloud Platform (GCP) Data Engineering Labs

Welcome! This directory contains hands-on labs, cloud architectures, and data engineering workflows built on Google Cloud Platform (GCP), organized by specialization track and course.

## Tech Stack & Cloud Services

- **Data Warehousing, Analytics & CDC:** BigQuery (Console UI, `bq` CLI, GoogleSQL, Standard SQL, DDL / CTAS, Time-Partitioned Tables), BigLake, Dataplex, Data Catalog (Policy Tags), Dataform (SQLX), Datastream (CDC Replication, Connection Profiles, Streams)
- **Streaming & Data Processing:** Dataflow (Streaming Templates, JavaScript UDFs), Managed Service for Apache Spark (Serverless Dataproc Runtime 2.3)
- **Compute & Serverless:** Compute Engine, Cloud Run, Cloud Run Functions (2nd gen, Node.js, Eventarc triggers), Google Cloud Marketplace, Infrastructure Manager, Cloud Shell (`gcloud` CLI)
- **Storage & Managed Databases:** Cloud Storage (`gcloud storage` / `gsutil`), Cloud SQL for MySQL 8.4, Cloud SQL for PostgreSQL 14 (`pgoutput` logical replication)
- **Messaging & Event Routing:** Pub/Sub, Eventarc, Cloud Logging
- **Visualization & BI:** Looker Studio / Data Studio (Combo Charts, Time-Series Charts, BigQuery Custom SQL Connectors)
- **Big Data & File Formats:** Apache Spark / PySpark (`SPARK_BATCH` Templates), Apache Avro, Apache Parquet, CSV
- **Containers & CI/CD:** Docker, Artifact Registry, Cloud Build, Node.js / Express
- **Networking & Security:** VPC Networks (Auto/Custom Mode), Private Google Access, External IP Routing, VPC Firewall Rules, Cloud SQL Authorized Networks, IP Allowlisting, Cloud IAM, Object ACLs
- **Application Stack:** Linux (Ubuntu / Debian 12 bookworm), Apache HTTP Server, MySQL, PostgreSQL, PHP (PDO)

## Repository Structure

```text
google_cloud/
├── bigquery_for_data_analysts/
│   └── exploring_an_ecommerce_dataset_using_sql_in_google_bigquery/  # BigQuery ecommerce SQL exploration, deduplication & challenges
├── google_cloud_fundamentals_core_infrastructure/
│   ├── get_started_with_virtual_private_cloud_networking_and_compute_engine/  # Custom VPC, multi-region VMs & firewall rules
│   ├── google_cloud_fundamentals/
│   │   ├── getting_started_with_cloud_marketplace/   # Deploying a LAMP stack via Cloud Marketplace
│   │   └── getting_started_with_cloud_storage_and_cloud_sql/  # Apache/PHP VM + Cloud Storage + Cloud SQL integration
│   └── hello_cloud_run/                              # Containerized Node.js app on Cloud Run
├── introduction_to_data_engineering_on_google_cloud/
│   ├── create_and_execute_a_sql_workflow_in_dataform/  # Declarative ELT SQLX workflow in Dataform & BigQuery
│   ├── creating_a_streaming_data_pipeline_for_a_real_time_dashboard_with_dataflow/ # Real-time Dataflow streaming pipeline to BigQuery & Looker Studio
│   ├── datastream_postgresql_replication_to_bigquery/ # Real-time CDC replication from Cloud SQL PostgreSQL
│   ├── lakehouse_qwik_start/                         # Unified Lakehouse with BigLake, Dataplex & Data Catalog
│   ├── loading_data_into_bigquery/                   # BigQuery data ingestion (CSV, GCS, DDL)
│   ├── use_cloud_run_functions_to_load_bigquery/     # Event-driven Cloud Run Function (2nd gen) loading Avro to BigQuery
│   └── use_managed_spark_to_load_bigquery/           # Serverless Managed Spark batch ingestion (Avro to BigQuery)
└── README.md                                         # Google Cloud lab overview and index
```

## Labs Summary

### BigQuery for Data Analysts (`bigquery_for_data_analysts/`)

- **Exploring an Ecommerce Dataset using SQL in Google BigQuery (`bigquery_for_data_analysts/exploring_an_ecommerce_dataset_using_sql_in_google_bigquery/`):** Starred the `data-to-insights` public project in BigQuery, inspected `ecommerce.all_sessions_raw` (`21,552,195` rows, `5.63 GB`) across **Schema**, **Details**, and **Preview** tabs, identified `615` duplicate record groups across all columns (`GROUP BY` + `HAVING num_duplicate_rows > 1`), verified zero duplicates on key columns in `ecommerce.all_sessions`, executed analytical queries (`21,493,109` product views, `389,934` unique visitors, channel breakdowns, `633` distinct product names, top viewed products with `type = 'PAGE'`, deduplicated per-visitor views via CTE, orders, units ordered, and `avg_per_order`), and solved SQL challenges covering non-frisbee conversion rates (`> 1,000` units), checkout funnel steps (`CASE` labels and `35.68%` cart-to-purchase rate), and high-quality abandoned carts (`sessionQualityDim > 60`, `426` sessions), finishing with **Score: 100 / 100**.

### Google Cloud Fundamentals: Core Infrastructure (`google_cloud_fundamentals_core_infrastructure/`)

- **Get Started with Virtual Private Cloud Networking and Compute Engine (`get_started_with_virtual_private_cloud_networking_and_compute_engine/`):** Inspected and deleted the default VPC network to demonstrate Compute Engine network dependencies, built an auto-mode VPC (`mynetwork`), deployed VMs across `asia-east1` and `us-central1`, and validated internal/external ICMP and SSH traffic behavior by progressively removing firewall rules (`allow-icmp`, `allow-custom`, `allow-ssh`).
- **Getting Started with Cloud Marketplace (`google_cloud_fundamentals/getting_started_with_cloud_marketplace/`):** Provisioned and deployed a turnkey LAMP stack (Linux, Apache, MySQL, PHP, phpMyAdmin) on an `e2-medium` Compute Engine VM (`lamp-1-vm`) using Google Cloud Marketplace and Infrastructure Manager, verifying public HTTP connectivity via its external IPv4 address.
- **Getting Started with Cloud Storage and Cloud SQL (`google_cloud_fundamentals/getting_started_with_cloud_storage_and_cloud_sql/`):** Deployed a Debian 12 Compute Engine web server (`bloghost`) running Apache + PHP (fixing the initial startup script with `apt-get update` so Apache installed properly), hosted a publicly readable banner image in a multi-regional Cloud Storage bucket (`us`), provisioned a Cloud SQL for MySQL 8.4 instance (`blog-db`) with an authorized CIDR network (`/32`), and integrated both services inside `index.php` via PHP PDO.
- **Hello Cloud Run (`hello_cloud_run/`):** Built a stateless Node.js / Express HTTP service, containerized it with Cloud Build, pushed the image to Artifact Registry, tested it locally in Cloud Shell, deployed it publicly to Cloud Run, and cleaned up all deployed artifacts.

### Introduction to Data Engineering on Google Cloud (`introduction_to_data_engineering_on_google_cloud/`)

- **Create and execute a SQL workflow in Dataform (`create_and_execute_a_sql_workflow_in_dataform/`):** Created a Dataform repository (`quickstart-repository`) and development workspace (`quickstart-workspace`) in `us-central1`, authored modular SQLX definitions (`quickstart-source` view and `quickstart-table` materialized table using `${ref(...)}` dependency resolution), granted BigQuery IAM permissions to the Dataform service account, and executed the workflow into BigQuery.
- **Creating a Streaming Data Pipeline for a Real-Time Dashboard with Dataflow (`creating_a_streaming_data_pipeline_for_a_real_time_dashboard_with_dataflow/`):** Created the `taxirides` dataset and `timestamp`-partitioned `taxirides.realtime` table in `europe-west1`, staged `schema.json`, `transform.js`, and `rt_taxidata.csv` in Cloud Storage, launched the `streaming-taxi-pipeline` Dataflow streaming template job (`Cloud Storage Text to BigQuery (Stream)`) with the `transform` JavaScript UDF on `e2-medium` workers, computed per-minute aggregations (`total_rides`, `total_revenue`, `total_passengers`) with `dashboard_sort`, stopped the pipeline (`Cancel`), and built real-time combo and `enroute` time-series charts (`Date Hour Minute`) in Data Studio / Looker Studio.
- **Datastream: PostgreSQL Replication to BigQuery (`datastream_postgresql_replication_to_bigquery/`):** Provisioned a Cloud SQL for PostgreSQL 14 instance (`postgres-db`) with logical decoding enabled, configured a publication and `pgoutput` logical replication slot, set up Datastream source/destination connection profiles with regional IP allowlisting, launched a continuous CDC stream (`test-stream`) in Merge write mode, and verified both initial backfill and live `INSERT`, `UPDATE`, and `DELETE` changes in BigQuery.
- **Lakehouse: Qwik Start (`lakehouse_qwik_start/`):** Configured a Cloud Resource connection (`us-central1.lakehouse`), built a unified lakehouse over external CSV/Parquet files and native BigQuery tables using BigLake and `EXTERNAL_QUERY`, organized assets under a Dataplex Lake (`lakehouse`), and enforced column-level access control using Data Catalog Policy Tags (`sensitive` data taxonomy).
- **Loading Data into BigQuery (`loading_data_into_bigquery/`):** Created a BigQuery dataset (`nyctaxi`), ingested a local CSV subset of 2016 NYC Yellow Taxi trips (`10,000` rows) with schema auto-detection, appended a second subset from Cloud Storage using `bq load --autodetect`, and materialized a filtered January subset (`nyctaxi.january_trips`) via GoogleSQL DDL (`CREATE TABLE AS SELECT`) to analyze fare and trip distance metrics.
- **Use Cloud Run Functions to Load BigQuery (`use_cloud_run_functions_to_load_bigquery/`):** Configured Eventarc and Pub/Sub IAM permissions (`roles/eventarc.eventReceiver` and `roles/pubsub.publisher`) in `us-east4`, created a staging Cloud Storage bucket and BigQuery dataset (`loadavro`), deployed a 2nd gen Node.js (`nodejs26`) Cloud Run function (`loadBigQueryFromAvro`) triggered by `google.storage.object.finalize`, uploaded `campaigns.avro` to automatically load `loadavro.campaigns` (`10` records) with schema auto-detection, and verified execution via `bq query` and Cloud Logging (`Score: 100 / 100`).
- **Use Managed Spark to Load BigQuery (`use_managed_spark_to_load_bigquery/`):** Enabled VPC Private Google Access on the `default` regional network (`us-central1`), staged a PySpark ingestion script and `campaigns.avro` in Cloud Storage, packaged open-source Dataproc templates into a Python `.egg` distribution, and submitted a serverless Managed Spark runtime `2.3` batch job (`gcloud dataproc batches submit pyspark`) to ingest `campaigns.avro` into BigQuery (`loadavro.campaigns`) with automatic schema inference.
