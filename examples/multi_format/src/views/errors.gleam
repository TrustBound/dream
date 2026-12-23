//// Shared error responses
////
//// Generic error responses used across the application.

import dream/http/response.{type Response, create_html_response}
import dream/http/status.{
  internal_server_error, not_found, unprocessable_content,
}

/// 404 Not Found response
///
/// ```gleam
/// import views/errors.{create_not_found}
///
/// pub fn render_example() {
///   create_not_found("Item not found")
/// }
/// ```
pub fn create_not_found(message: String) -> Response {
  create_html_response(
    not_found,
    "<h1>404 Not Found</h1><p>" <> message <> "</p>",
  )
}

/// 500 Internal Server Error response
///
/// ```gleam
/// import views/errors.{internal_error}
///
/// pub fn render_example() {
///   internal_error()
/// }
/// ```
pub fn internal_error() -> Response {
  create_html_response(
    internal_server_error,
    "<h1>500 Internal Server Error</h1>",
  )
}

/// 400 Bad Request response
///
/// ```gleam
/// import views/errors.{bad_request}
///
/// pub fn render_example() {
///   bad_request()
/// }
/// ```
pub fn bad_request() -> Response {
  create_html_response(status.bad_request, "<h1>400 Bad Request</h1>")
}

/// 401 Unauthorized response
///
/// ```gleam
/// import views/errors.{unauthorized}
///
/// pub fn render_example() {
///   unauthorized("Item not found")
/// }
/// ```
pub fn unauthorized(message: String) -> Response {
  create_html_response(
    status.unauthorized,
    "<h1>401 Unauthorized</h1><p>" <> message <> "</p>",
  )
}

/// 403 Forbidden response
///
/// ```gleam
/// import views/errors.{forbidden}
///
/// pub fn render_example() {
///   forbidden("Item not found")
/// }
/// ```
pub fn forbidden(message: String) -> Response {
  create_html_response(
    status.forbidden,
    "<h1>403 Forbidden</h1><p>" <> message <> "</p>",
  )
}

/// 422 Unprocessable Content response
///
/// ```gleam
/// import views/errors.{create_unprocessable_content}
///
/// pub fn render_example() {
///   create_unprocessable_content("Item not found")
/// }
/// ```
pub fn create_unprocessable_content(message: String) -> Response {
  create_html_response(
    unprocessable_content,
    "<h1>422 Unprocessable Content</h1><p>" <> message <> "</p>",
  )
}

/// 409 Conflict response
///
/// ```gleam
/// import views/errors.{conflict}
///
/// pub fn render_example() {
///   conflict("Item not found")
/// }
/// ```
pub fn conflict(message: String) -> Response {
  create_html_response(
    status.conflict,
    "<h1>409 Conflict</h1><p>" <> message <> "</p>",
  )
}
