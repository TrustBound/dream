//// Response helper utilities
////
//// Common helpers for handling responses in controllers.

import dream/http/api.{type Error, type Response}
import dream/http/error.{
  BadRequest, Conflict, Forbidden, InternalServerError, NotFound, Unauthorized,
  UnprocessableContent,
}
import dream/http/response.{create_text_response}
import dream/http/status.{
  bad_request, conflict, forbidden, internal_server_error, not_found,
  unauthorized, unprocessable_content,
}

/// Handle Dream errors and convert to appropriate HTTP responses
///
/// ```gleam
/// import utilities/response_helpers.{handle_error}
///
/// pub fn preview(failure) {
///   handle_error(failure)
/// }
/// ```
pub fn handle_error(failure: Error) -> Response {
  case failure {
    BadRequest(message) ->
      create_text_response(bad_request, "Bad Request: " <> message)
    Unauthorized(_message) -> create_text_response(unauthorized, "Unauthorized")
    Forbidden(_message) -> create_text_response(forbidden, "Forbidden")
    NotFound(message) ->
      create_text_response(not_found, "Not Found: " <> message)
    Conflict(message) -> create_text_response(conflict, "Conflict: " <> message)
    UnprocessableContent(message) ->
      create_text_response(unprocessable_content, "Unprocessable: " <> message)
    InternalServerError(_message) ->
      create_text_response(internal_server_error, "Internal Server Error")
  }
}
