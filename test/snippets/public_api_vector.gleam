//// Public API rule 1: a public type comes complete. The vector module of
//// dream_postgres is stood in by snippets/public_api/vector, so the test
//// needs no database.

import gleam/result.{try}
import snippets/public_api/vector.{
  type VectorError, get_vector_dimensions, list_to_vector, vector_to_list,
}

pub fn numbers_and_size(
  floats: List(Float),
) -> Result(#(List(Float), Int), VectorError) {
  use embedding <- try(list_to_vector(floats))
  Ok(#(vector_to_list(embedding), get_vector_dimensions(embedding)))
}
