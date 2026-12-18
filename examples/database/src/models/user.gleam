//// User model - data operations only
////
//// This module handles database operations and returns domain types.
//// Presentation logic (JSON encoding) lives in views/user_view.

import dream/http/error.{type Error, InternalServerError, NotFound}
import dream_errors
import dream_postgres/error.{type PostgresError} as _
import dream_postgres/pool.{type Connection}
import gleam/dynamic/decode
import gleam/list
import gleam/option
import gleam/result
import gleam/time/timestamp
import sql
import types/user.{type User, User}

/// List all users
pub fn list(db: Connection) -> Result(List(User), Error) {
  sql.list_users(db)
  |> result.map(list.map(_, row_to_user))
  |> result.map_error(to_http_error)
}

/// Get a single user by ID
pub fn get(db: Connection, id: Int) -> Result(User, Error) {
  sql.get_user(db, id)
  |> result.map(row_to_user)
  |> result.map_error(to_http_error)
}

/// Create a new user
pub fn create(
  db: Connection,
  name: String,
  email: String,
) -> Result(User, Error) {
  sql.create_user(db, name, email)
  |> result.map(row_to_user)
  |> result.map_error(to_http_error)
}

/// Update a user
pub fn update(
  db: Connection,
  id: Int,
  name: String,
  email: String,
) -> Result(User, Error) {
  sql.update_user(db, name, email, id)
  |> result.map(row_to_user)
  |> result.map_error(to_http_error)
}

/// Delete a user
pub fn delete(db: Connection, id: Int) -> Result(Nil, Error) {
  sql.delete_user(db, id)
  |> result.replace(Nil)
  |> result.map_error(to_http_error)
}

/// Decoder for user create/update requests
pub fn decoder() -> decode.Decoder(#(String, String)) {
  use name <- decode.field("name", decode.string)
  use email <- decode.field("email", decode.string)
  decode.success(#(name, email))
}

// Private helpers - all named functions

fn row_to_user(row: sql.User) -> User {
  User(
    id: row.id,
    name: row.name,
    email: row.email,
    created_at: option.unwrap(row.created_at, timestamp.system_time()),
  )
}

/// A query that finds no row is a 404. Every other failure is a 500.
fn to_http_error(error: dream_errors.Error(PostgresError)) -> Error {
  case error {
    dream_errors.NotFound(..) -> NotFound("User not found")
    _ -> InternalServerError("Database error")
  }
}
