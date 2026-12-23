//// Public API rule 3: users build and match on a range, so its constructors
//// are public. The range module of dream_postgres is stood in by
//// snippets/public_api/range, so the test needs no database.

import gleam/int.{to_string}
import snippets/public_api/range.{
  type Range, EmptyRange, Exclusive, Inclusive, Range, Unbounded,
}

pub fn from_today(today: Int) -> Range(Int) {
  Range(lower: Inclusive(today), upper: Unbounded)
}

pub fn describe_start(days: Range(Int)) -> String {
  case days {
    EmptyRange -> "empty"
    Range(lower: Unbounded, ..) -> "no start"
    Range(lower: Inclusive(day), ..) -> "from day " <> to_string(day)
    Range(lower: Exclusive(day), ..) -> "after day " <> to_string(day)
  }
}
