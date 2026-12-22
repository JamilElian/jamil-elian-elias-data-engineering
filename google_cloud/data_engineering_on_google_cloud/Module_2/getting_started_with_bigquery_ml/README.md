# Getting Started with BigQuery ML (GSP247)

## Overview

This hands-on lab demonstrates how to build, train, evaluate, and run inference with **BigQuery ML** using standard SQL queries. Working in project `qwiklabs-gcp-03-7fc8c32a7144` with account `student-01-146f253389b5@qwiklabs.net`, the workflow creates the `bqml_lab` dataset, trains a binary logistic regression model (`bqml_lab.sample_model`) over Google Analytics sessions (`bigquery-public-data.google_analytics_sample.ga_sessions_*`), inspects training curves and metrics, evaluates the model with `ml.EVALUATE`, generates top-10 purchase predictions by country and by `fullVisitorId` via `ml.PREDICT`, and finishes with **Score: 100 / 100**.

---

## Lab Objectives

- Create a BigQuery dataset (`bqml_lab`) in project `qwiklabs-gcp-03-7fc8c32a7144`.
- Train a binary logistic regression model (`bqml_lab.sample_model`) using `CREATE OR REPLACE MODEL` on up to `100,000` sessions from `2016-08-01` to `2017-06-31`.
- Inspect model training metrics (`Loss`, `Duration`, `Learn rate`) in both Graph and Table views.
- Evaluate the model on held-out sessions (`2017-07-01` to `2017-08-01`) with `ml.EVALUATE`.
- Predict top-10 purchases per country and per visitor (`fullVisitorId`) using `ml.PREDICT`.

---

## BigQuery ML Architecture

```text
┌────────────────────────────────────────────────────────────────┐
│ Public Source Data                                             │
│  └── bigquery-public-data.google_analytics_sample.ga_sessions_*│
│        ├── Train Window: 20160801 - 20170631 (LIMIT 100000)    │
│        └── Eval / Pred Window: 20170701 - 20170801             │
└───────────────────────────────┬────────────────────────────────┘
                                │ SQL DDL (CREATE OR REPLACE MODEL)
                                ▼
┌────────────────────────────────────────────────────────────────┐
│ BigQuery ML (qwiklabs-gcp-03-7fc8c32a7144)                     │
│  ├── Dataset: bqml_lab                                         │
│  ├── Model:   sample_model (model_type = 'logistic_reg')       │
│  │     ├── Features: os, is_mobile, country, pageviews         │
│  │     └── Label:    IF(totals.transactions IS NULL, 0, 1)     │
│  ├── ml.EVALUATE() -> precision, recall, accuracy, f1, roc_auc │
│  └── ml.PREDICT()  -> top 10 countries & top 10 fullVisitorId  │
└────────────────────────────────────────────────────────────────┘
```

### Lab Summary & Configuration Details

| Area | Identifier / Details | Configuration / Outcome |
| :--- | :--- | :--- |
| **Lab & Score** | `GSP247` — Getting Started with BigQuery ML | Account `student-01-146f253389b5@qwiklabs.net`; project `qwiklabs-gcp-03-7fc8c32a7144`; **Score: 100 / 100** |
| **Dataset & Model** | `bqml_lab.sample_model` | Binary logistic regression (`logistic_reg`), `10` iterations, final training loss `0.0437` / eval loss `0.0335` |
| **Evaluation Metrics** | `ml.EVALUATE` (`20170701`–`20170801`) | Precision `~0.4727`, Recall `~0.0726`, Accuracy `~0.9854`, F1 `~0.1259`, Log Loss `~0.0467`, ROC AUC `~0.9765` |
| **Inference Queries** | `ml.PREDICT` (Country & User) | Top 10 countries by predicted purchases and top 10 `fullVisitorId` predictions (`3.6 MB` scanned on user query) |

---

## Source Code (`src/`)

### `src/01_create_dataset.sh`

```bash
PROJECT_ID="qwiklabs-gcp-03-7fc8c32a7144"
DATASET_ID="bqml_lab"

bq --location=US mk --dataset "${PROJECT_ID}:${DATASET_ID}"
```

### `src/02_create_logistic_regression_model.sql`

```sql
#standardSQL
CREATE OR REPLACE MODEL `bqml_lab.sample_model`
OPTIONS(model_type='logistic_reg') AS
SELECT
  IF(totals.transactions IS NULL, 0, 1) AS label,
  IFNULL(device.operatingSystem, "") AS os,
  device.isMobile AS is_mobile,
  IFNULL(geoNetwork.country, "") AS country,
  IFNULL(totals.pageviews, 0) AS pageviews
FROM
  `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE
  _TABLE_SUFFIX BETWEEN '20160801' AND '20170631'
LIMIT 100000;
```

### `src/03_evaluate_model.sql`

```sql
#standardSQL
SELECT
  *
FROM
  ml.EVALUATE(MODEL `bqml_lab.sample_model`, (
    SELECT
      IF(totals.transactions IS NULL, 0, 1) AS label,
      IFNULL(device.operatingSystem, "") AS os,
      device.isMobile AS is_mobile,
      IFNULL(geoNetwork.country, "") AS country,
      IFNULL(totals.pageviews, 0) AS pageviews
    FROM
      `bigquery-public-data.google_analytics_sample.ga_sessions_*`
    WHERE
      _TABLE_SUFFIX BETWEEN '20170701' AND '20170801'
  ));
```

### `src/04_predict_purchases_per_country.sql`

```sql
#standardSQL
SELECT
  country,
  SUM(predicted_label) AS total_predicted_purchases
FROM
  ml.PREDICT(MODEL `bqml_lab.sample_model`, (
    SELECT
      IFNULL(device.operatingSystem, "") AS os,
      device.isMobile AS is_mobile,
      IFNULL(totals.pageviews, 0) AS pageviews,
      IFNULL(geoNetwork.country, "") AS country
    FROM
      `bigquery-public-data.google_analytics_sample.ga_sessions_*`
    WHERE
      _TABLE_SUFFIX BETWEEN '20170701' AND '20170801'
  ))
GROUP BY country
ORDER BY total_predicted_purchases DESC
LIMIT 10;
```

### `src/05_predict_purchases_per_user.sql`

```sql
#standardSQL
SELECT
  fullVisitorId,
  SUM(predicted_label) AS total_predicted_purchases
FROM
  ml.PREDICT(MODEL `bqml_lab.sample_model`, (
    SELECT
      IFNULL(device.operatingSystem, "") AS os,
      device.isMobile AS is_mobile,
      IFNULL(totals.pageviews, 0) AS pageviews,
      IFNULL(geoNetwork.country, "") AS country,
      fullVisitorId
    FROM
      `bigquery-public-data.google_analytics_sample.ga_sessions_*`
    WHERE
      _TABLE_SUFFIX BETWEEN '20170701' AND '20170801'
  ))
GROUP BY fullVisitorId
ORDER BY total_predicted_purchases DESC
LIMIT 10;
```

---

## Directory Structure

```text
getting_started_with_bigquery_ml/
├── screenshots/ # Step-by-step execution screenshots (.PNG)
├── src/
│   ├── 01_create_dataset.sh
│   ├── 02_create_logistic_regression_model.sql
│   ├── 03_evaluate_model.sql
│   ├── 04_predict_purchases_per_country.sql
│   └── 05_predict_purchases_per_user.sql
└── README.md    # Lab documentation, architecture diagram, SQL/CLI scripts, and verification evidence
```

---

## Step-by-Step Execution & Verification Evidence

### Setup & Task 1: Creating the Dataset

1. **Lab Initialization:** Opened **Getting Started with BigQuery ML** (`ID: GSP247`, `Score: 0 / 100`, `42m left`) with project ID `qwiklabs-gcp-03-7fc8c32a7144`.
   ![Lab Overview And Credentials](screenshots/01_lab_overview_credentials.PNG)

2. **Google Account Welcome Screen:** Clicked **I understand** for account `student-01-146f253389b5@qwiklabs.net`.
   ![Account Welcome Screen](screenshots/02_account_welcome_i_understand.PNG)

3. **Google Cloud Terms Acceptance:** Selected **Spain**, accepted the Terms of Service, and clicked **Agree and continue**.
   ![GCP Terms Acceptance](screenshots/03_gcp_welcome_spain_agree_continue.PNG)

4. **Navigating to BigQuery:** Opened the navigation menu and selected **BigQuery**.
   ![Navigate To BigQuery](screenshots/04_gcp_nav_bigquery.PNG)

5. **Opening Create Dataset Menu:** Clicked the project actions menu in BigQuery Explorer and selected **Create dataset**.
   ![Project Menu Create Dataset](screenshots/05_project_menu_create_dataset.PNG)

6. **Configuring `bqml_lab` Dataset:** Entered Dataset ID `bqml_lab` and clicked **Create dataset**.
   ![Create Dataset bqml_lab](screenshots/06_create_dataset_bqml_lab.PNG)

7. **Task 1 Checkpoint Verified:** Completed **Create a BigQuery dataset** (*Assessment Completed!*).
   ![Task 1 Verified](screenshots/07_task1_create_dataset_verified.PNG)

---

### Task 2: Creating and Training the Model

8. **Training Execution In Progress:** Executed `CREATE OR REPLACE MODEL bqml_lab.sample_model` (`logistic_reg`) and monitored the asynchronous job in the **Execution** tab (`57 sec 292 ms`).
   ![Create Model Training Execution](screenshots/08_create_model_training_execution.PNG)

9. **Model Created Successfully:** Confirmed `Successfully created model named sample_model` and verified `sample_model` under `bqml_lab > Models`.
   ![Create Model Sample Model Created](screenshots/09_create_model_sample_model_created.PNG)

10. **Task 2 Checkpoint Verified:** Completed **Create a model to predict visitor transaction** (*Assessment Completed!*).
    ![Task 2 Verified](screenshots/10_task2_create_model_verified.PNG)

---

### Model Inspection & Task 3: Evaluating the Model

11. **Training Metrics (Graph View):** Inspected the `Loss`, `Duration (seconds)`, and `Learn rate` curves for `sample_model`.
    ![Model Training Metrics Graph](screenshots/11_model_training_metrics_graph.PNG)

12. **Training Metrics (Table View):** Reviewed iterations `0` through `9` (`Training Data Loss: 0.0437`, `Evaluation Data Loss: 0.0335`).
    ![Model Training Metrics Table](screenshots/12_model_training_metrics_table.PNG)

13. **Model Evaluation Results:** Ran `ml.EVALUATE` on `20170701`–`20170801`, obtaining precision `~0.4727`, recall `~0.0726`, accuracy `~0.9854`, F1 score `~0.1259`, log loss `~0.0467`, and ROC AUC `~0.9765`.
    ![Evaluate Model Metrics Results](screenshots/13_evaluate_model_metrics_results.PNG)

14. **Task 3 Checkpoint Verified:** Completed **Evaluate the Model** (*Assessment Completed!*).
    ![Task 3 Verified](screenshots/14_task3_evaluate_model_verified.PNG)

---

### Task 4 & Task 5: Predictions & Knowledge Check

15. **Predict Purchases per Country Verified:** Completed **Predict purchases per country** (*Assessment Completed!*).
    ![Task 4 Predict Country Verified](screenshots/15_task4_predict_country_verified.PNG)

16. **Predict Purchases per User Results:** Ran `ml.PREDICT` grouped by `fullVisitorId` (`3.6 MB` processed) and returned the top 10 visitors by predicted transactions.
    ![Predict Purchases Per User Results](screenshots/16_predict_purchases_per_user_results.PNG)

17. **Predict Purchases per User Verified:** Completed **Predict purchases per user** (*Assessment Completed!*).
    ![Task 4 Predict User Verified](screenshots/17_task4_predict_user_verified.PNG)

18. **Knowledge Check Verified:** Completed and validated the **Test your understanding** questions in BigQuery ML.
    ![Task 5 Knowledge Check Verified](screenshots/18_task5_knowledge_check_verified.PNG)

19. **Lab Completed (`Score: 100 / 100`):** Finished **Getting Started with BigQuery ML** (`GSP247`) with **Score: 100 / 100** (`12m left`).
    ![Lab Completed Score 100](screenshots/19_lab_completed_score_100_end.PNG)
