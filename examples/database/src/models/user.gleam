//// User model - data operations only
////
//// This module handles database operations and returns domain types.
//// Presentation logic (JSON encoding) lives in views/user_view.

import dream/http/error.{type Error, InternalServerError, NotFound}
import dream_errors
import dream_postgres/error.{type PostgresError} as _
import dream_postgres/pool.{type Connection}
import gleam/dynamic/decode.{type Decoder, field, string, success}
import gleam/list
import gleam/option.{unwrap}
import gleam/result.{map, map_error, replace}
import gleam/time/timestamp.{system_time}
import sql.{create_user, delete_user, find_users, get_user, set_user}
import types/user.{type User, User}

/// List all users
///
/// ```gleam
/// import models/user.{list}
///
/// pub fn load_example(database) {
///   list(database)
/// }
/// ```
pub fn list(database: Connection) -> Result(List(User), Error) {
  find_users(database)
  |> map(list.map(_, row_to_user))
  |> map_error(error_to_http_error)
}

/// Get a single user by ID
///
/// ```gleam
/// import models/user.{get}
///
/// pub fn load_example(database) {
///   get(7, database)
/// }
/// ```
pub fn get(id: Int, database: Connection) -> Result(User, Error) {
  get_user(id, database)
  |> map(row_to_user)
  |> map_error(error_to_http_error)
}

/// Create a new user
///
/// ```gleam
/// import models/user.{create}
///
/// pub fn preview(database) {
///   create("Alex", "alex@example.org", database)
/// }
/// ```
pub fn create(
  name: String,
  email: String,
  database: Connection,
) -> Result(User, Error) {
  create_user(name, email, database)
  |> map(row_to_user)
  |> map_error(error_to_http_error)
}

/// Update a user
///
/// ```gleam
/// import models/user.{update}
///
/// pub fn change_example(database) {
///   update(7, "Alex", "alex@example.org", database)
/// }
/// ```
pub fn update(
  id: Int,
  name: String,
  email: String,
  database: Connection,
) -> Result(User, Error) {
  set_user(name, email, id, database)
  |> map(row_to_user)
  |> map_error(error_to_http_error)
}

/// Delete a user
///
/// ```gleam
/// import models/user.{delete}
///
/// pub fn change_example(database) {
///   delete(7, database)
/// }
/// ```
pub fn delete(id: Int, database: Connection) -> Result(Nil, Error) {
  delete_user(id, database)
  |> replace(Nil)
  |> map_error(error_to_http_error)
}

/// Decoder for user create/update requests
///
/// ```gleam
/// import models/user.{decoder}
///
/// pub fn preview() {
///   decoder()
/// }
/// ```
pub fn decoder() -> Decoder(#(String, String)) {
  use name <- field("name", string)
  use email <- field("email", string)
  success(#(name, email))
}

// Private helpers - all named functions

fn row_to_user(row: sql.User) -> User {
  User(
    id: row.id,
    name: row.name,
    email: row.email,
    created_at: unwrap(row.created_at, system_time()),
  )
}

/// A query that finds no row is a 404. Every other failure is a 500.
fn error_to_http_error(error: dream_errors.Error(PostgresError)) -> Error {
  case error {
    dream_errors.NotFound(..) -> NotFound("User not found")
    _ -> InternalServerError("Database error")
  }
}
