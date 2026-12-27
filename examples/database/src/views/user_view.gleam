//// User view - presentation logic for users
////
//// Pure formatting functions: User → String
//// No Result types, no Response types, no error handling.

import dream_json/json_encoders.{timestamp}
import gleam/json.{type Json, array, int, object, string, to_string}
import gleam/list.{map}
import gleam/option.{Some}
import types/user.{type User}

/// Format single user as JSON string
///
/// ```gleam
/// import views/user_view.{record_to_json}
///
/// pub fn render_example(user) {
///   record_to_json(user)
/// }
/// ```
pub fn record_to_json(user: User) -> String {
  to_json_object(user)
  |> to_string()
}

/// Format list of users as JSON array string
///
/// ```gleam
/// import views/user_view.{list_to_json}
///
/// pub fn render_example(users) {
///   list_to_json(users)
/// }
/// ```
pub fn list_to_json(users: List(User)) -> String {
  map(users, to_json_object)
  |> array(from: _, of: identity)
  |> to_string()
}

// Private helpers - all named functions

fn to_json_object(user: User) -> Json {
  object([
    #("id", int(user.id)),
    #("name", string(user.name)),
    #("email", string(user.email)),
    #("created_at", timestamp(Some(user.created_at))),
  ])
}

fn identity(x: a) -> a {
  x
}
