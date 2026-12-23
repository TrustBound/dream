//// Post domain type
////
//// Pure domain type - no serialization logic.

import gleam/option.{type Option}
import gleam/time/timestamp.{type Timestamp}

/// A stored article and the identifier of its author.
pub type Post {
  /// Build a post from its persisted fields.
  Post(
    id: Int,
    user_id: Int,
    title: String,
    content: Option(String),
    created_at: Timestamp,
  )
}
