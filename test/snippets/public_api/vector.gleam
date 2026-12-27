//// Stands in for the vector module of dream_postgres in the public API
//// snippets, so they need no database.

pub opaque type Vector {
  Vector(numbers: List(Float))
}

pub type VectorError {
  EmptyVector
}

pub fn list_to_vector(numbers: List(Float)) -> Result(Vector, VectorError) {
  case numbers {
    [] -> Error(EmptyVector)
    _ -> Ok(Vector(numbers:))
  }
}

pub fn vector_to_list(vector: Vector) -> List(Float) {
  vector.numbers
}

pub fn get_vector_dimensions(vector: Vector) -> Int {
  count(vector.numbers, 0)
}

fn count(numbers: List(Float), total: Int) -> Int {
  case numbers {
    [] -> total
    [_, ..rest] -> count(rest, total + 1)
  }
}
