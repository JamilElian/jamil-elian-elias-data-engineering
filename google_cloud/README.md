# Google Cloud Platform (GCP) Data Engineering Labs

Welcome! This directory contains hands-on labs, cloud architectures, and data engineering workflows built on **Google Cloud Platform (GCP)**, organized by specialization track and course.

---

## Tech Stack & Cloud Services

* **Data Warehousing, Analytics & CDC:** BigQuery (Console UI, `bq` CLI, GoogleSQL, DDL / CTAS), Datastream (CDC Replication, Connection Profiles, Streams)
* **Compute & Serverless:** Compute Engine, Cloud Run, Google Cloud Marketplace, Infrastructure Manager, Cloud Shell (`gcloud` CLI)
* **Storage & Managed Databases:** Cloud Storage (`gcloud storage` / `gsutil`), Cloud SQL for MySQL 8.4, Cloud SQL for PostgreSQL 14 (`pgoutput` logical replication)
* **Containers & CI/CD:** Docker, Artifact Registry, Cloud Build, Node.js / Express
* **Networking & Security:** VPC Networks (Auto/Custom Modes), External IP Routing, VPC Firewall Rules, Cloud SQL Authorized Networks, IP Allowlisting, Object ACLs
* **Application Stacks:** Linux (Ubuntu / Debian 12 bookworm), Apache HTTP Server, MySQL, PostgreSQL, PHP (PDO)

---

## Repository Structure

```text
google_cloud/
├── google_cloud_fundamentals_core_infrastructure/
│   ├── get_started_with_virtual_private_cloud_netowrking_and_compute_engine/ # Custom VPC, multi-region VMs & firewall rules
│   ├── google_cloud_fundamentals/
│   │   ├── getting_started_with_cloud_marketplace/                         # Deploying a LAMP stack via Cloud Marketplace
│   │   └── getting_started_with_cloud_storage_and_cloud_sql/               # Apache/PHP VM + Cloud Storage + Cloud SQL integration
│   └── hello_cloud_run/                                                    # Containerized Node.js app on Cloud Run
├── introduction_to_data_engineering_on_google_cloud/
│   ├── loading_data_into_bigquery/                                         # BigQuery data ingestion (CSV, GCS, DDL)
│   └── datastream_postgresql_replication_to_bigquery/                      # Real-time CDC replication from Cloud SQL PostgreSQL to BigQuery
└── README.md                                                               # Google Cloud labs overview and index
```

---

## Labs Summary

### Google Cloud Fundamentals: Core Infrastructure (`google_cloud_fundamentals_core_infrastructure/`)

* **Get Started with Virtual Private Cloud Networking and Compute Engine (`get_started_with_virtual_private_cloud_netowrking_and_compute_engine/`):** Inspected and deleted the `default` VPC network to demonstrate Compute Engine network dependencies, built an auto-mode VPC (`mynetwork`), deployed VMs across `asia-east1` and `us-central1`, and validated internal/external ICMP and SSH traffic behavior by progressively removing firewall rules (`allow-icmp`, `allow-custom`, `allow-ssh`).
* **Getting Started with Cloud Marketplace (`google_cloud_fundamentals/getting_started_with_cloud_marketplace/`):** Provisioned and deployed a turnkey **LAMP stack** (Linux, Apache, MySQL, PHP, phpMyAdmin) onto an `e2-medium` **Compute Engine** VM (`lamp-1-vm`) using **Google Cloud Marketplace** and **Infrastructure Manager**, verifying public HTTP connectivity via its external IPv4 address.
* **Getting Started with Cloud Storage and Cloud SQL (`google_cloud_fundamentals/getting_started_with_cloud_storage_and_cloud_sql/`):** Deployed a Debian 12 **Compute Engine** web server (`bloghost`) running **Apache + PHP** (fixing the initial startup script with `apt-get update` so Apache installed properly), hosted a publicly readable banner image in a multi-regional **Cloud Storage** bucket (`US`), provisioned a **Cloud SQL for MySQL 8.4** instance (`blog-db`) with an authorized CIDR network (`/32`), and integrated both services inside `index.php` via PHP PDO.
* **Hello Cloud Run (`hello_cloud_run/`):** Built a stateless **Node.js / Express** HTTP service, containerized it with **Cloud Build**, pushed the image to **Artifact Registry**, tested it locally in **Cloud Shell**, deployed it publicly to **Cloud Run**, and cleaned up all deployed artifacts.

### Introduction to Data Engineering on Google Cloud (`introduction_to_data_engineering_on_google_cloud/`)

* **Loading Data into BigQuery (`loading_data_into_bigquery/`):** Created a BigQuery dataset (`nyctaxi`), ingested a local CSV subset of 2018 NYC Yellow Taxi trips (`10,018` rows) with schema auto-detection, appended a second subset from **Google Cloud Storage** using `bq load --noreplace`, and materialized a filtered January subset (`nyctaxi.january_trips`) via GoogleSQL **DDL (`CREATE TABLE AS SELECT`)** to analyze fare and trip distance metrics.
* **Datastream: PostgreSQL Replication to BigQuery (`datastream_postgresql_replication_to_bigquery/`):** Provisioned a **Cloud SQL for PostgreSQL 14** instance (`postgres-db`) with logical decoding enabled, configured a publication and `pgoutput` logical replication slot, set up Datastream source/destination connection profiles with regional IP allowlisting, launched a continuous CDC stream (`test-stream`) in `Merge` write mode, and verified both initial backfill and live `INSERT`, `UPDATE`, and `DELETE` changes in BigQuery.
