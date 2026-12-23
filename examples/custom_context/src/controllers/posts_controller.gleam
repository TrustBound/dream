//// posts_controller.gleam
////
//// Controller for custom context example routes.
//// Follows Rails controller naming conventions.
//// Assumes authentication is handled by middleware.

import context.{type AuthContext}
import dream/http/api.{type Request, type Response, require_string}
import dream/http/response.{create_text_response}
import dream/http/status.{internal_server_error, ok}
import dream_http_client/client.{
  type HttpResponse, RequestError, ResponseError, add_header, body_text, host,
  method, new, path, scheme, send, transport_error_to_string,
}
import gleam/http.{Get, Https} as _
import gleam/result
import services.{type Services}
import utilities/response_helpers.{handle_error}
import views/post_view.{format_error, format_index, format_show}

/// Index action - displays hello world
///
/// ```gleam
/// import controllers/posts_controller.{index}
///
/// pub fn handle_request(request, context, services) {
///   index(request, context, services)
/// }
/// ```
pub fn index(
  _request: Request,
  _context: AuthContext,
  _services: Services,
) -> Response {
  create_text_response(ok, format_index())
}

/// Show action - demonstrates path parameters and makes HTTPS request
///
/// ```gleam
/// import controllers/posts_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  request: Request,
  _context: AuthContext,
  _services: Services,
) -> Response {
  let result = {
    use user_id <- result.try(require_string(request, "id"))
    use post_id <- result.try(require_string(request, "post_id"))
    Ok(#(user_id, post_id))
  }

  case result {
    Ok(#(user_id, post_id)) -> make_request_and_respond(user_id, post_id)
    Error(failure) -> handle_error(failure)
  }
}

fn make_request_and_respond(user_id: String, post_id: String) -> Response {
  let request =
    new()
    |> method(Get)
    |> scheme(Https)
    |> host("jsonplaceholder.typicode.com")
    |> path("/posts")
    |> add_header("User-Agent", "Dream-Custom-Context-Example")

  get_post_response(request, user_id, post_id)
}

/// Returns the body of an upstream response as text.
fn get_text(response: HttpResponse) -> String {
  case body_text(response) {
    Ok(text) -> text
    Error(Nil) -> "The body is not text"
  }
}

fn get_post_response(request, user_id: String, post_id: String) {
  case send(request) {
    Ok(response) ->
      create_text_response(
        ok,
        format_show(user_id, post_id, get_text(response)),
      )
    Error(ResponseError(response: response)) ->
      create_text_response(
        internal_server_error,
        format_error(get_text(response)),
      )
    Error(RequestError(error: transport_error)) ->
      create_text_response(
        internal_server_error,
        format_error(transport_error_to_string(transport_error)),
      )
  }
}
