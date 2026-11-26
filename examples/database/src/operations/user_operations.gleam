//// User operations - Business logic for user management
////
//// This module contains pure domain logic for user operations.
//// It calls the functions that dream_model generated in models/user,
//// which return data errors, and maps them to Dream errors with the texts
//// for the client.

import dream/http/error.{from_shared}
import dream_errors
import dream_postgres/client.{type Connection}
import gleam/result.{map_error}
import models/user.{
  type User, type UserCause, Query, UsersEmailKey, Violated, create, delete, get,
  list, update,
}

/// Get a user by ID
pub fn get_user(db: Connection, id: Int) -> Result(User, error.Error) {
  get(db, id)
  |> map_error(user_error)
}

/// List all users
pub fn list_users(db: Connection) -> Result(List(User), error.Error) {
  list(db)
  |> map_error(user_error)
}

/// Create a new user
pub fn create_user(
  db: Connection,
  name: String,
  email: String,
) -> Result(User, error.Error) {
  create(db, name, email)
  |> map_error(user_error)
}

/// Update a user
pub fn update_user(
  db: Connection,
  id: Int,
  name: String,
  email: String,
) -> Result(User, error.Error) {
  update(db, name, email, id)
  |> map_error(user_error)
}

/// Delete a user
pub fn delete_user(db: Connection, id: Int) -> Result(Nil, error.Error) {
  delete(db, id)
  |> map_error(user_error)
}

/// The Dream error of a model error. A missing row and a taken email keep
/// their own texts. The match names each constraint of `UserConstraint`,
/// so a new `-- unique:` hint does not compile until it has a text. Every
/// other error goes through `error.from_shared`, which never shows the
/// developer message of the model error.
fn user_error(model_error: dream_errors.Error(UserCause)) -> error.Error {
  case model_error {
    dream_errors.NotFound(..) -> error.NotFound("User not found")
    dream_errors.Conflict(cause: Violated(constraint:, ..), ..) ->
      case constraint {
        UsersEmailKey -> error.Conflict("Email already taken")
      }
    dream_errors.Conflict(cause: Query(..), ..)
    | dream_errors.Invalid(..)
    | dream_errors.Unavailable(..)
    | dream_errors.Timeout(..)
    | dream_errors.Failed(..) -> from_shared(model_error)
  }
}
