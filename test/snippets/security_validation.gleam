//// SECURITY.md: Dream checks the type of a parameter, and your code checks
//// the business rules.

import dream/http/api.{
  type Request, type Response, bad_request, create_text_response, not_found, ok,
  require_int,
}
import dream/http/error.{get_error_message}
import gleam/int.{to_string}
import gleam/list.{contains}

/// The users that exist, by id.
pub type Database {
  Database(user_ids: List(Int))
}

pub fn show_user(request: Request, database: Database) -> Response {
  // Dream validates this is an integer
  case require_int(request, "user_id") {
    // YOU must validate business rules
    Ok(user_id) -> show_valid_user(database, user_id)
    Error(param_error) ->
      create_text_response(bad_request, get_error_message(param_error))
  }
}

fn show_valid_user(database: Database, user_id: Int) -> Response {
  case user_id > 0 {
    True -> fetch_user(database, user_id)
    False -> create_text_response(bad_request, "Invalid user ID")
  }
}

fn fetch_user(database: Database, user_id: Int) -> Response {
  case contains(database.user_ids, user_id) {
    True -> create_text_response(ok, "User " <> to_string(user_id))
    False -> create_text_response(not_found, "User not found")
  }
}
