//// Error response helpers

import dream/http/response.{type Response, create_html_response}
import dream/http/status.{
  bad_request, internal_server_error, not_found, unprocessable_content,
}
import templates/components/layout_components.{build_page}
import templates/pages/error.{render}

/// Report that the requested resource does not exist.
///
/// ```gleam
/// import views/errors.{create_not_found}
///
/// pub fn render_example() {
///   create_not_found("Item not found")
/// }
/// ```
pub fn create_not_found(message: String) -> Response {
  let content = render(error_title: "Not Found", error_message: message)
  let html = build_page("Not Found", content)
  create_html_response(not_found, html)
}

/// Explain why the request cannot be parsed.
///
/// ```gleam
/// import views/errors.{create_bad_request}
///
/// pub fn render_example() {
///   create_bad_request("Item not found")
/// }
/// ```
pub fn create_bad_request(message: String) -> Response {
  let content = render(error_title: "Bad Request", error_message: message)
  let html = build_page("Bad Request", content)
  create_html_response(bad_request, html)
}

/// Signal that the request needs authentication.
///
/// ```gleam
/// import views/errors.{unauthorized}
///
/// pub fn render_example() {
///   unauthorized("Item not found")
/// }
/// ```
pub fn unauthorized(message: String) -> Response {
  let content = render(error_title: "Unauthorized", error_message: message)
  let html = build_page("Unauthorized", content)
  create_html_response(status.unauthorized, html)
}

/// Report that the current user cannot perform this action.
///
/// ```gleam
/// import views/errors.{forbidden}
///
/// pub fn render_example() {
///   forbidden("Item not found")
/// }
/// ```
pub fn forbidden(message: String) -> Response {
  let content = render(error_title: "Forbidden", error_message: message)
  let html = build_page("Forbidden", content)
  create_html_response(status.forbidden, html)
}

/// Report a validation failure in an otherwise readable request.
///
/// ```gleam
/// import views/errors.{create_unprocessable_content}
///
/// pub fn render_example() {
///   create_unprocessable_content("Item not found")
/// }
/// ```
pub fn create_unprocessable_content(message: String) -> Response {
  let content =
    render(error_title: "Unprocessable Content", error_message: message)
  let html = build_page("Unprocessable Content", content)
  create_html_response(unprocessable_content, html)
}

/// Report that the requested change conflicts with the stored state.
///
/// ```gleam
/// import views/errors.{conflict}
///
/// pub fn render_example() {
///   conflict("Item not found")
/// }
/// ```
pub fn conflict(message: String) -> Response {
  let content = render(error_title: "Conflict", error_message: message)
  let html = build_page("Conflict", content)
  create_html_response(status.conflict, html)
}

/// Represent an unexpected service failure as a server error.
///
/// ```gleam
/// import views/errors.{internal_error}
///
/// pub fn render_example() {
///   internal_error()
/// }
/// ```
pub fn internal_error() -> Response {
  let content =
    render(
      error_title: "Internal Server Error",
      error_message: "An unexpected error occurred. Please try again later.",
    )
  let html = build_page("Internal Server Error", content)
  create_html_response(internal_server_error, html)
}
