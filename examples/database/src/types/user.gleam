//// User domain type
////
//// Pure domain type - no serialization logic.

import gleam/time/timestamp.{type Timestamp}

/// The identity and profile fields of an application user.
pub type User {
  /// Build a user from its persisted fields.
  User(id: Int, name: String, email: String, created_at: Timestamp)
}
