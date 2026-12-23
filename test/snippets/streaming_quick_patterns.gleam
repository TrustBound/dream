//// Streaming quick reference: response patterns
////
//// A proxy stream, a large CSV export and a controller that streams only
//// one of its formats, as shown in the Recipes section of docs/reference/streaming-api.md.

import dream/http/request.{type Request, get_query_param}
import dream/http/response.{
  type Response, create_json_response, create_stream_response,
  create_text_response,
}
import dream/http/status.{bad_request, internal_server_error, ok}
import gleam/bit_array.{from_string}
import gleam/int
import gleam/io.{println_error}
import gleam/json.{type Json, array, object, string}
import gleam/option.{Some}
import gleam/result.{lazy_unwrap}
import gleam/yielder.{append, from_list, single}

pub type User {
  User(id: Int, name: String, email: String)
}

pub type Services {
  Services(list_users: fn() -> Result(List(User), String))
}

pub fn proxy(_request: Request, _context, _services) -> Response {
  // Simulate proxying from external API
  let stream =
    from_list(["Chunk 1\n", "Chunk 2\n", "Chunk 3\n"])
    |> yielder.map(from_string)

  create_stream_response(ok, stream, "text/plain")
}

pub fn export_users(
  _request: Request,
  _context,
  services: Services,
) -> Response {
  case services.list_users() {
    Ok(users) -> {
      let header = single(<<"id,name,email\n":utf8>>)
      let rows =
        from_list(users)
        |> yielder.map(user_to_csv_row)
        |> yielder.map(from_string)

      let csv_stream = append(header, rows)

      create_stream_response(ok, csv_stream, "text/csv")
    }
    Error(reason) -> {
      println_error("Service request failed. " <> reason)

      create_text_response(internal_server_error, "Could not load users")
    }
  }
}

pub fn get_users(request: Request, context, services: Services) -> Response {
  let format = get_query_param(request.query, "format")

  get_users_by_format(format, request, context, services)
}

fn user_to_csv_row(user: User) -> String {
  int.to_string(user.id) <> "," <> user.name <> "," <> user.email <> "\n"
}

fn export_users_json(services: Services) -> Response {
  services.list_users()
  |> result.map(users_to_json)
  |> result.map(create_json_response(ok, _))
  |> lazy_unwrap(fn() {
    create_text_response(internal_server_error, "Could not load users")
  })
}

fn users_to_json(users: List(User)) -> String {
  array(users, user_to_json)
  |> json.to_string()
}

fn user_to_json(user: User) -> Json {
  object([
    #("id", json.int(user.id)),
    #("name", string(user.name)),
    #("email", string(user.email)),
  ])
}

fn get_users_by_format(format, request: Request, context, services: Services) {
  case format {
    Some("csv") -> export_users(request, context, services)
    Some("json") -> export_users_json(services)
    _ -> create_text_response(bad_request, "Use ?format=csv or ?format=json")
  }
}
