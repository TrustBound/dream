//// Concepts: a view that formats a user as JSON, CSV or HTML

import dream/http/api.{
  type PathParam, type Response, create_html_response, create_json_response,
  create_text_response,
}
import dream/http/status.{ok}
import gleam/int
import gleam/json.{object}
import gleam/option.{Some}
import gleam/string.{replace}

pub type User {
  User(id: Int, email: String, name: String)
}

pub fn respond(user: User, param: PathParam) -> Response {
  case param.format {
    Some("json") -> create_json_response(ok, to_json(user))
    Some("csv") -> create_text_response(ok, to_csv(user))
    _ -> create_html_response(ok, to_html(user))
  }
}

pub fn to_json(user: User) -> String {
  object([
    #("id", json.int(user.id)),
    #("email", json.string(user.email)),
    #("name", json.string(user.name)),
  ])
  |> json.to_string()
}

pub fn to_csv(user: User) -> String {
  "id,email,name\n"
  <> int.to_string(user.id)
  <> ","
  <> quote_csv_field(user.email)
  <> ","
  <> quote_csv_field(user.name)
  <> "\n"
}

pub fn to_html(user: User) -> String {
  "<p>" <> escape_html(user.name) <> " (" <> escape_html(user.email) <> ")</p>"
}

fn quote_csv_field(field: String) -> String {
  "\"" <> replace(field, "\"", "\"\"") <> "\""
}

fn escape_html(text: String) -> String {
  text
  |> replace("&", "&amp;")
  |> replace("<", "&lt;")
  |> replace(">", "&gt;")
  |> replace("\"", "&quot;")
}
