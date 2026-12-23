//// Naming conventions: Request and Response Processing
////
//// `handle_{noun}` does the work for a request, `route_{noun}` sends a
//// request to its controller, and `match_{noun}` compares a value with a
//// pattern.

import dream/dream.{route_request}
import dream/http/api.{
  type Request, type Response, create_text_response, get_header, ok,
}
import dream/http/error.{
  type Error, Unauthorized, error_to_status_code, get_error_message,
}
import dream/http/request.{type Method, Get}
import dream/router.{route}
import gleam/list.{all, contains, length, zip}
import gleam/option.{None, Some}
import gleam/string.{split, starts_with}

pub fn handle_request(request: Request) -> Response {
  case handle_authentication(request) {
    Ok(_request) -> create_text_response(ok, "Welcome")
    Error(error) -> handle_error(error)
  }
}

pub fn handle_error(error: Error) -> Response {
  create_text_response(error_to_status_code(error), get_error_message(error))
}

pub fn handle_authentication(request: Request) -> Result(Request, Error) {
  case get_header(request.headers, "Authorization") {
    Some(_token) -> Ok(request)
    None -> Error(Unauthorized("Missing Authorization header"))
  }
}

pub fn respond(request: Request) -> Response {
  let app_router =
    router.router()
    |> route(method: Get, path: "/", controller: home, middleware: [])
  route_request(app_router, request, Nil, Nil)
}

pub fn match_method(allowed: List(Method), method: Method) -> Bool {
  contains(allowed, method)
}

pub fn match_path(pattern: String, path: String) -> Bool {
  let pattern_segments = split(pattern, "/")
  let path_segments = split(path, "/")
  length(pattern_segments) == length(path_segments)
  && all(zip(pattern_segments, path_segments), match_segment)
}

fn match_segment(segments: #(String, String)) -> Bool {
  let #(pattern_segment, path_segment) = segments
  starts_with(pattern_segment, ":") || pattern_segment == path_segment
}

fn home(_request, _context, _services) {
  create_text_response(ok, "Home")
}
