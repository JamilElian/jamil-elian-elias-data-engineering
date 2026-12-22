# Perform Vector Search with BigQuery

## Overview

This hands-on lab demonstrates how to perform semantic text similarity search directly inside **BigQuery** using remote embedding models, vector indexes, and `VECTOR_SEARCH`. Working in project `qwiklabs-gcp-04-2ddd5ea93e15` with account `student-01-883e44b1ab9a@qwiklabs.net`, the workflow creates the remote model `bqml_lab.embedding_model` (`text-embedding-005`), generates embeddings for up to `5,000` patent records from `bqml_lab.patent_data` into `bqml_lab.embeddings`, creates an `IVF` vector index (`my_index`) with `COSINE` distance, checks index status via `INFORMATION_SCHEMA.VECTOR_INDEXES`, runs a `VECTOR_SEARCH` query for `"improving online shopper search results"`, and finishes with **Score: 100 / 100**.

---

## Lab Objectives

- Verify or enable required APIs (`BigQuery API`, `BigQuery Connection API`, and Agent Platform / Vertex AI API).
- Create a remote embedding model (`bqml_lab.embedding_model`) backed by `text-embedding-005`.
- Generate and materialize `bqml_lab.embeddings` from `bqml_lab.patent_data` using `ML.GENERATE_EMBEDDING`.
- Create an `IVF` vector index (`my_index`) with `COSINE` distance (`num_lists: 100`) and monitor its status.
- Run a semantic similarity search with `VECTOR_SEARCH` (`top_k => 5`, `fraction_lists_to_search: 0.01`).

---

## Vector Search Architecture

```text
┌────────────────────────────────────────────────────────────────┐
│ Source Table                                                   │
│  └── bqml_lab.patent_data (title, url, abstract AS content)    │
└───────────────────────────────┬────────────────────────────────┘
                                │ ML.GENERATE_EMBEDDING (LIMIT 5000)
                                ▼
┌────────────────────────────────────────────────────────────────┐
│ BigQuery Vector Search (qwiklabs-gcp-04-2ddd5ea93e15)          │
│  ├── Remote Model: bqml_lab.embedding_model (text-embedding-005)│
│  ├── Table:        bqml_lab.embeddings                         │
│  ├── Vector Index: my_index (IVF, COSINE, num_lists: 100)      │
│  ├── Status Check: INFORMATION_SCHEMA.VECTOR_INDEXES           │
│  └── Query:        VECTOR_SEARCH(..., top_k => 5)              │
└────────────────────────────────────────────────────────────────┘
```

### Lab Summary & Configuration Details

| Area | Identifier / Details | Configuration / Outcome |
| :--- | :--- | :--- |
| **Lab & Score** | Perform Vector Search with BigQuery | Account `student-01-883e44b1ab9a@qwiklabs.net`; project `qwiklabs-gcp-04-2ddd5ea93e15`; **Score: 100 / 100** |
| **Remote Model** | `bqml_lab.embedding_model` | `REMOTE WITH CONNECTION DEFAULT`, endpoint `text-embedding-005` |
| **Embeddings Table** | `bqml_lab.embeddings` | Generated from `bqml_lab.patent_data` (`LIMIT 5000`), filtered with `LENGTH(ml_generate_embedding_status) = 0` |
| **Vector Index** | `my_index` | `IVF`, `COSINE`, `num_lists: 100`; verified `ACTIVE` in `VECTOR_INDEXES` (`29.3 MB` on creation, `10 MB` on status check) |
| **Similarity Search** | `VECTOR_SEARCH` | Query `"improving online shopper search results"`, `top_k => 5`, `fraction_lists_to_search: 0.01` |

---

## Source Code (`src/`)

### `src/01_enable_apis.sh`

```bash
PROJECT_ID="qwiklabs-gcp-04-2ddd5ea93e15"

gcloud services enable \
  bigquery.googleapis.com \
  bigqueryconnection.googleapis.com \
  aiplatform.googleapis.com \
  --project="${PROJECT_ID}"
```

### `src/02_create_embedding_model.sql`

```sql
CREATE OR REPLACE MODEL `bqml_lab.embedding_model`
  REMOTE WITH CONNECTION DEFAULT
  OPTIONS (ENDPOINT = 'text-embedding-005');
```

### `src/03_generate_embeddings_table.sql`

```sql
CREATE OR REPLACE TABLE `bqml_lab.embeddings` AS
SELECT * FROM ML.GENERATE_EMBEDDING(
  MODEL `bqml_lab.embedding_model`,
  (
    SELECT
      title,
      url,
      abstract AS content
    FROM
      `bqml_lab.patent_data`
    LIMIT 5000
  )
)
WHERE LENGTH(ml_generate_embedding_status) = 0;
```

### `src/04_create_vector_index.sql`

```sql
CREATE OR REPLACE VECTOR INDEX my_index
ON `bqml_lab.embeddings`(ml_generate_embedding_result)
OPTIONS(
  index_type = 'IVF',
  distance_type = 'COSINE',
  ivf_options = '{"num_lists":100}'
);
```

### `src/05_check_vector_index_status.sql`

```sql
SELECT
  table_name,
  index_name,
  index_status,
  coverage_percentage,
  last_refresh_time,
  disable_reason
FROM `qwiklabs-gcp-04-2ddd5ea93e15.bqml_lab.INFORMATION_SCHEMA.VECTOR_INDEXES`;
```

### `src/06_vector_search_similarity.sql`

```sql
SELECT query.query, base.title, base.content
FROM VECTOR_SEARCH(
  TABLE `bqml_lab.embeddings`, 'ml_generate_embedding_result',
  (
    SELECT ml_generate_embedding_result, content AS query
    FROM ML.GENERATE_EMBEDDING(
      MODEL `bqml_lab.embedding_model`,
      (SELECT 'improving online shopper search results' AS content)
    )
  ),
  top_k => 5,
  options => '{"fraction_lists_to_search": 0.01}'
);
```

---

## Directory Structure

```text
perform_vector_search_with_bigquery/
├── screenshots/ # Step-by-step execution screenshots (.PNG)
├── src/
│   ├── 01_enable_apis.sh
│   ├── 02_create_embedding_model.sql
│   ├── 03_generate_embeddings_table.sql
│   ├── 04_create_vector_index.sql
│   ├── 05_check_vector_index_status.sql
│   └── 06_vector_search_similarity.sql
└── README.md    # Lab documentation, architecture diagram, SQL/CLI scripts, and verification evidence
```

---

## Step-by-Step Execution & Verification Evidence

### Setup & Task 1: Remote Embedding Model

1. **Lab Initialization:** Opened **Perform Vector Search with BigQuery** (`1 Credit`, `Score: 0 / 100`, `1h 14m left`) with project ID `qwiklabs-gcp-04-2ddd5ea93e15`.
   ![Lab Overview And Credentials](screenshots/01_lab_overview_credentials.PNG)

2. **Google Account Welcome Screen:** Clicked **I understand** for account `student-01-883e44b1ab9a@qwiklabs.net`.
   ![Account Welcome Screen](screenshots/02_account_welcome_i_understand.PNG)

3. **Google Cloud Terms Acceptance:** Selected **Spain**, accepted the Terms of Service, and clicked **Agree and continue**.
   ![GCP Terms Acceptance](screenshots/03_gcp_welcome_spain_agree_continue.PNG)

4. **Navigating to BigQuery Studio:** Opened the navigation menu and selected **BigQuery > Studio**.
   ![Navigate To BigQuery Studio](screenshots/04_gcp_nav_bigquery_studio.PNG)

5. **Embedding Model Created:** Executed `CREATE OR REPLACE MODEL bqml_lab.embedding_model` (`text-embedding-005`) and confirmed `Successfully created model named embedding_model`.
   ![Create Embedding Model Success](screenshots/05_create_embedding_model_success.PNG)

6. **Task 1 Checkpoint Verified:** Completed **Create an ML model** (*Assessment Completed!*).
   ![Task 1 Verified](screenshots/06_task1_create_model_verified.PNG)

---

### Task 2 & Task 3: Embeddings Table & Vector Index

7. **Embeddings Table Created:** Generated `bqml_lab.embeddings` using `ML.GENERATE_EMBEDDING` over `bqml_lab.patent_data`.
   ![Create Embeddings Table Success](screenshots/07_create_embeddings_table_success.PNG)

8. **Task 2 Checkpoint Verified:** Completed **Create a table named 'embeddings' by using a BigQuery ML model** (*Assessment Completed!*).
   ![Task 2 Verified](screenshots/08_task2_embeddings_table_verified.PNG)

9. **Vector Index Creation Initiated:** Started `CREATE OR REPLACE VECTOR INDEX my_index` (`IVF`, `COSINE`, `num_lists: 100`, `29.3 MB` processed) on `bqml_lab.embeddings`.
   ![Create Vector Index Initiated](screenshots/09_create_vector_index_initiated.PNG)

10. **Task 3 Checkpoint Verified:** Completed **Create a vector index on the 'embeddings' table** (*Assessment Completed!*).
    ![Task 3 Verified](screenshots/10_task3_vector_index_verified.PNG)

---

### Index Status & Task 4: Vector Similarity Search

11. **Index Status Check:** Queried `INFORMATION_SCHEMA.VECTOR_INDEXES` (`10 MB` processed), confirming `my_index` is `ACTIVE` (`coverage_percentage: 0`, `last_refresh_time: null` at check time).
    ![Check Vector Index Status](screenshots/11_check_vector_index_status.PNG)

12. **Similarity Search Results:** Executed `VECTOR_SEARCH` for `"improving online shopper search results"` (`top_k => 5`, `fraction_lists_to_search: 0.01`) and reviewed matching patents.
    ![Vector Search Results](screenshots/12_vector_search_results.PNG)

13. **Task 4 Checkpoint Verified:** Completed **Perform a text similarity search using the vector index** (*Assessment Completed!*).
    ![Task 4 Verified](screenshots/13_task4_vector_search_verified.PNG)

14. **Lab Completed (`Score: 100 / 100`):** Finished **Perform Vector Search with BigQuery** with **Score: 100 / 100** (`53m left`).
    ![Lab Completed Score 100](screenshots/14_lab_completed_score_100_end.PNG)
