//// Dream vs raw Mist: path parameters with raw Mist
////
//// The handler parses the path by hand, and show_user has no way to reach a
//// database.

import gleam/bytes_tree.{from_string}
import gleam/http.{Get}
import gleam/http/request.{type Request}
import gleam/http/response.{type Response, new, set_body}
import gleam/int.{parse, to_string}
import gleam/string.{split}
import mist.{type Connection, type ResponseData, Bytes}

pub fn handle_request(request: Request(Connection)) -> Response(ResponseData) {
  case request.method, parse_user_path(request.path) {
    Get, Ok(id) -> show_user(id)
    _, _ -> not_found()
  }
}

fn parse_user_path(path: String) -> Result(Int, Nil) {
  case split(path, "/") {
    ["", "users", id_text] -> parse(id_text)
    _ -> Error(Nil)
  }
}

fn show_user(id: Int) -> Response(ResponseData) {
  // How does this function reach the database? A global? The process
  // dictionary? One more argument on every function in between?
  new(200)
  |> set_body(Bytes(from_string("User " <> to_string(id))))
}

fn not_found() -> Response(ResponseData) {
  new(404)
  |> set_body(Bytes(from_string("Not Found")))
}
