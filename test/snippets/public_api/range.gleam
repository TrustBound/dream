//// Stands in for the range module of dream_postgres in the public API
//// snippets, so they need no database.

pub type Range(value) {
  EmptyRange
  Range(lower: Bound(value), upper: Bound(value))
}

pub type Bound(value) {
  Inclusive(value)
  Exclusive(value)
  Unbounded
}
