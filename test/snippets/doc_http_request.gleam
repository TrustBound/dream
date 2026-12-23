//// Examples for the doc comments of `dream/http/request`.

import dream/http/error.{get_error_message}
import dream/http/request.{
  type Request, Http, Http1, Http2, Http3, Https, InvalidUtf8, MalformedBody,
  ReadFailed, get_body_as_string, get_int_param, get_param, get_string_param,
  method_to_string,
}
import dream/http/response.{
  type Response, create_json_response, create_text_response,
}
import dream/http/status.{bad_request, ok}
import gleam/int
import gleam/json.{object, string}
import gleam/option.{type Option}

pub fn describe_protocol(request: Request) -> String {
  case request.protocol {
    Http -> "Insecure connection"
    Https -> "Secure connection"
  }
}

pub fn describe_version(request: Request) -> String {
  case request.version {
    Http1 -> "HTTP/1.1"
    Http2 -> "HTTP/2"
    Http3 -> "HTTP/3 (QUIC)"
  }
}

pub fn show_user(request: Request, _context, _services) -> Response {
  // Access request data
  let method = method_to_string(request.method)
  let path = request.path

  // Read the body as text and the path parameter as an Int
  create_user_response(request, method, path)
}

pub fn show_body(request: Request, _context, _services) -> Response {
  case get_body_as_string(request) {
    Ok(body) -> create_text_response(ok, body)
    Error(ReadFailed(_)) ->
      create_text_response(bad_request, "Body read failed")
    Error(InvalidUtf8) ->
      create_text_response(bad_request, "Body is not valid UTF-8")
  }
}

// Route: /users/:id
// Request: /users/123
pub fn read_user_id(
  request: Request,
) -> Result(#(String, Result(Int, Nil)), String) {
  case get_param(request, "id") {
    // param.value is "123", param.as_int is Ok(123)
    Ok(param) -> Ok(#(param.value, param.as_int))
    Error(reason) -> Error(get_error_message(reason))
  }
}

// Route: /users/:id
// Request: /users/123.json
pub fn read_user_id_with_format(
  request: Request,
) -> Result(#(String, Option(String), Result(Int, Nil)), String) {
  case get_param(request, "id") {
    // param.value is "123", param.format is Some("json"), param.as_int is Ok(123)
    Ok(param) -> Ok(#(param.value, param.format, param.as_int))
    Error(reason) -> Error(get_error_message(reason))
  }
}

// Route: /users/:id
// Request: /users/123
pub fn show_user_by_id(request: Request, _context, _services) -> Response {
  case get_int_param(request, "id") {
    Ok(id) -> create_text_response(ok, "User " <> int.to_string(id))
    Error(reason) ->
      create_json_response(bad_request, error_json(get_error_message(reason)))
  }
}

// Route: /users/:name
// Request: /users/john
pub fn show_user_by_name(request: Request, _context, _services) -> Response {
  case get_string_param(request, "name") {
    Ok(name) -> create_text_response(ok, "User " <> name)
    Error(reason) ->
      create_json_response(bad_request, error_json(get_error_message(reason)))
  }
}

fn error_json(message: String) -> String {
  json.to_string(object([#("error", string(message))]))
}

fn create_user_response(request: Request, method, path) {
  case get_body_as_string(request), get_int_param(request, "id") {
    Ok(body), Ok(id) ->
      create_text_response(
        ok,
        method <> " " <> path <> " " <> int.to_string(id) <> " " <> body,
      )
    Error(InvalidUtf8), _ | Error(ReadFailed(MalformedBody)), _ ->
      create_text_response(bad_request, "Request body is not text")
    Ok(_body), Error(reason) ->
      create_text_response(bad_request, get_error_message(reason))
  }
}
