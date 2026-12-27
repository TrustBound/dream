//// The user model that the testing guide's examples test.

import dream/http/validation.{type ValidationError, validate_json}
import gleam/dynamic/decode.{type Decoder, field, int, success}
import gleam/list.{find}
import gleam/option.{type Option, from_result}
import gleam/result.{map}
import gleam/string.{contains}

pub type User {
  User(id: Int, name: String, email: String)
}

pub fn create_user(name: String, email: String) -> Result(User, String) {
  validate_email(email)
  |> map(fn(valid_email) { User(id: 1, name: name, email: valid_email) })
}

pub fn validate_email(email: String) -> Result(String, String) {
  case contains(email, "@") {
    True -> Ok(email)
    False -> Error("Email must contain @")
  }
}

pub fn list_users() -> List(User) {
  [
    User(id: 1, name: "Alice", email: "alice@example.com"),
    User(id: 2, name: "Bob", email: "bob@example.com"),
  ]
}

pub fn find_user(id: Int) -> Option(User) {
  list_users()
  |> find(fn(user) { user.id == id })
  |> from_result()
}

pub fn validate_user(json_body: String) -> Result(User, List(ValidationError)) {
  validate_json(json_body, user_decoder())
}

fn user_decoder() -> Decoder(User) {
  use id <- field("id", int)
  use name <- field("name", decode.string)
  use email <- field("email", decode.string)
  success(User(id: id, name: name, email: email))
}
