//// Streaming guide: CSV export patterns
////
//// User CSV exports, buffered and streamed, as shown in the "Common Patterns"
//// and "Performance Considerations" sections of docs/guides/streaming.md.

import dream/http/request.{type Request}
import dream/http/response.{
  type Response, create_stream_response, create_text_response,
}
import dream/http/status.{internal_server_error, ok}
import gleam/bit_array.{from_string}
import gleam/int.{to_string}
import gleam/list
import gleam/result.{lazy_unwrap}
import gleam/string.{concat}
import gleam/yielder.{type Yielder, from_list, prepend}

pub type User {
  User(id: Int, name: String, email: String)
}

pub type Services {
  Services(list_users: fn() -> Result(List(User), String))
}

pub fn export_users_csv(
  _request: Request,
  _context,
  services: Services,
) -> Response {
  services.list_users()
  |> result.map(from_list)
  |> result.map(users_to_csv_stream)
  |> result.map(create_csv_stream_response)
  |> lazy_unwrap(create_error_response)
}

// BAD for large exports: the whole CSV is one string in memory
pub fn export_users_buffered(users: List(User)) -> Response {
  let csv = concat(["id,name,email\n", ..list.map(users, user_to_csv_row)])
  create_text_response(ok, csv)
}

// GOOD for large exports: each row is made when the client reads it
pub fn export_users_streamed(users: Yielder(User)) -> Response {
  let csv_stream = users_to_csv_stream(users)
  create_stream_response(ok, csv_stream, "text/csv")
}

fn users_to_csv_stream(users: Yielder(User)) -> Yielder(BitArray) {
  users
  |> yielder.map(user_to_csv_row)
  |> prepend("id,name,email\n")
  |> yielder.map(from_string)
}

fn create_csv_stream_response(stream: Yielder(BitArray)) -> Response {
  create_stream_response(ok, stream, "text/csv")
}

fn create_error_response() -> Response {
  create_text_response(internal_server_error, "Could not load users")
}

fn user_to_csv_row(user: User) -> String {
  to_string(user.id) <> "," <> user.name <> "," <> user.email <> "\n"
}
