//// Custom context type for authenticated requests
////
//// This module defines a custom context type that extends the basic
//// request context with authenticated user information.

import gleam/option.{type Option, None}

/// The identity and profile fields of an application user.
pub type User {
  /// Build a user from its persisted fields.
  User(id: String, email: String, role: String)
}

/// Request identity and the user identified by authentication.
pub type AuthContext {
  /// Build the context for a single request.
  AuthContext(request_id: String, user: Option(User))
}

/// Initial context used before authentication identifies a user.
pub const context = AuthContext(request_id: "", user: None)
