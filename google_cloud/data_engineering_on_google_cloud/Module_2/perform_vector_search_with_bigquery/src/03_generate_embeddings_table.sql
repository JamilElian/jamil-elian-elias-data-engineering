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
