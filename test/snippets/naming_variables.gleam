//// Naming conventions: Variable and Parameter Naming
////
//// The types and helpers that the three `show_user` controllers share:
//// `naming_variables_good` uses full, short names, `naming_variables_abbreviated`
//// uses abbreviations, and `naming_variables_verbose` uses names that are
//// too long.

import dream/http/api.{type Response, create_text_response, ok}
import dream/http/error.{
  type Error, NotFound, error_to_status_code, get_error_message,
}
import gleam/list.{find}
import gleam/result.{replace_error}

pub type User {
  User(id: Int, name: String)
}

pub type Services {
  Services(users: List(User))
}

pub fn find_user(users: List(User), id: Int) -> Result(User, Error) {
  find(users, fn(user) { user.id == id })
  |> replace_error(NotFound("User not found"))
}

pub fn respond_with_user(user_result: Result(User, Error)) -> Response {
  case user_result {
    Ok(user) -> create_text_response(ok, user.name)
    Error(error) ->
      create_text_response(
        error_to_status_code(error),
        get_error_message(error),
      )
  }
}
