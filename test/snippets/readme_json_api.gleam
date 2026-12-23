//// README: JSON APIs
////
//// A controller that reads a user from Services and returns JSON, as shown
//// in the root README.

import dream/http/api.{create_json_response, not_found, ok}
import gleam/json.{int, object, string, to_string}
import gleam/list.{find}

pub type User {
  User(id: Int, name: String)
}

pub type Services {
  Services(database: List(User))
}

pub fn get_user(_request, _context, services: Services) {
  case find_user(services.database, id: 1) {
    Ok(user) -> create_json_response(ok, user_to_json(user))
    Error(Nil) -> create_json_response(not_found, "{}")
  }
}

fn find_user(database: List(User), id id: Int) -> Result(User, Nil) {
  find(database, fn(user) { user.id == id })
}

fn user_to_json(user: User) -> String {
  object([#("id", int(user.id)), #("name", string(user.name))])
  |> to_string
}
