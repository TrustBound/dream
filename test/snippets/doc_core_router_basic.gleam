//// Example for the `dream/router` module doc: basic routing.

import dream/http/error.{get_error_message}
import dream/http/request.{Get, Post, get_string_param}
import dream/http/response.{create_text_response}
import dream/http/status.{bad_request, created, ok}
import dream/router.{route, router}

pub fn create_router() {
  router()
  |> route(method: Get, path: "/", controller: index, middleware: [])
  |> route(
    method: Get,
    path: "/users/:id",
    controller: show_user,
    middleware: [],
  )
  |> route(
    method: Post,
    path: "/users",
    controller: create_user,
    middleware: [],
  )
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Index")
}

fn show_user(incoming_request, _context, _services) {
  case get_string_param(incoming_request, "id") {
    Ok(id) -> create_text_response(ok, "User " <> id)
    Error(reason) ->
      create_text_response(bad_request, get_error_message(reason))
  }
}

fn create_user(_request, _context, _services) {
  create_text_response(created, "Created")
}
