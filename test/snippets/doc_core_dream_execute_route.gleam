//// Example for the doc of `dream.execute_route`.

import dream/dream.{run_route}
import dream/http/error.{get_error_message}
import dream/http/request.{type Request, Get, get_param}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{bad_request, not_found, ok}
import dream/router.{find_route, route, router}
import gleam/option.{None, Some}

pub fn handle(request: Request) -> Response {
  let app_router =
    router()
    |> route(
      method: Get,
      path: "/users/:id",
      controller: show_user,
      middleware: [],
    )
  case find_route(app_router, request) {
    // execute_route sets the params, then runs the middleware and the
    // controller: GET /users/7 gives "User 7"
    Some(#(matched_route, params)) ->
      run_route(matched_route, request, params, Nil, Nil)
    None -> create_text_response(not_found, "Route not found")
  }
}

fn show_user(request: Request, _context, _services) -> Response {
  case get_param(request, "id") {
    Ok(param) -> create_text_response(ok, "User " <> param.value)
    Error(reason) ->
      create_text_response(bad_request, get_error_message(reason))
  }
}
