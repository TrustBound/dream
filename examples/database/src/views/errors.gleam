//// Shared error responses
////
//// Generic error responses used across the application.
//// Views handle domain-specific formatting, this handles common HTTP errors.

import dream/http/response.{type Response, create_json_response}
import dream/http/status.{
  bad_request, internal_server_error, not_found, unprocessable_content,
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
  create_json_response(not_found, "{\"error\": \"" <> message <> "\"}")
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
  create_json_response(
    internal_server_error,
    "{\"error\": \"Internal server error\"}",
  )
}

/// 400 Bad Request response
///
/// ```gleam
/// import views/errors.{create_bad_request}
///
/// pub fn render_example() {
///   create_bad_request("Item not found")
/// }
/// ```
pub fn create_bad_request(message: String) -> Response {
  create_json_response(bad_request, "{\"error\": \"" <> message <> "\"}")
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
  create_json_response(
    status.unauthorized,
    "{\"error\": \"" <> message <> "\"}",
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
  create_json_response(status.forbidden, "{\"error\": \"" <> message <> "\"}")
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
  create_json_response(
    unprocessable_content,
    "{\"error\": \"" <> message <> "\"}",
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
  create_json_response(status.conflict, "{\"error\": \"" <> message <> "\"}")
}
