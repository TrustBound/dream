//// User operations - Business logic for user management
////
//// This module contains pure domain logic for user operations.
//// It returns Result types with dream.Error.

import dream/http/error.{type Error}
import dream_postgres/pool.{type Connection}
import models/user.{create, delete, get, list, update} as _
import types/user.{type User}

/// Get a user by ID
///
/// ```gleam
/// import operations/user_operations.{get_user}
///
/// pub fn load_example(database) {
///   get_user(7, database)
/// }
/// ```
pub fn get_user(id: Int, database: Connection) -> Result(User, Error) {
  get(id, database)
}

/// List all users
///
/// ```gleam
/// import operations/user_operations.{find_users}
///
/// pub fn load_example(database) {
///   find_users(database)
/// }
/// ```
pub fn find_users(database: Connection) -> Result(List(User), Error) {
  list(database)
}

/// Create a new user
///
/// ```gleam
/// import operations/user_operations.{create_user}
///
/// pub fn preview(database) {
///   create_user("Alex", "alex@example.org", database)
/// }
/// ```
pub fn create_user(
  name: String,
  email: String,
  database: Connection,
) -> Result(User, Error) {
  create(name, email, database)
}

/// Update a user
///
/// ```gleam
/// import operations/user_operations.{set_user}
///
/// pub fn change_example(database) {
///   set_user(7, "Alex", "alex@example.org", database)
/// }
/// ```
pub fn set_user(
  id: Int,
  name: String,
  email: String,
  database: Connection,
) -> Result(User, Error) {
  update(id, name, email, database)
}

/// Delete a user
///
/// ```gleam
/// import operations/user_operations.{delete_user}
///
/// pub fn change_example(database) {
///   delete_user(7, database)
/// }
/// ```
pub fn delete_user(id: Int, database: Connection) -> Result(Nil, Error) {
  delete(id, database)
}
