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
