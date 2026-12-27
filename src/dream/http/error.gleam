//// Dream unified error type
////
//// Guide: [Grow a JSON API](https://hexdocs.pm/dream/3.0.0/guides/api-patterns.html).
////
//// A single error type used throughout Dream applications for both
//// HTTP-level validation errors and domain-level operation errors.
//// This eliminates the need for error conversion between layers.
////
//// ## Philosophy
////
//// Instead of having separate error types for HTTP validation, database operations,
//// and business logic, Dream uses one unified Error type. This means you can return
//// errors from any layer without conversion, and the type system tracks them naturally.
////
//// ## Usage
////
//// Return errors from controllers, models, or operations using the same type:
////
//// ### Return errors from any layer <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_error_module.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// //// Example for the module doc of `dream/http/error`.
////
//// import dream/http/error.{type Error, BadRequest, NotFound}
//// import gleam/list.{find, length}
//// import gleam/result.{replace_error}
////
//// pub type User {
////   User(id: Int, name: String)
//// }
////
//// pub fn get_user(users: List(User), id: Int) -> Result(User, Error) {
////   find(users, fn(user) { user.id == id })
////   |> replace_error(NotFound("User not found"))
//// }
////
//// pub fn create_user(users: List(User), name: String) -> Result(User, Error) {
////   case name {
////     "" -> Error(BadRequest("Name must not be empty"))
////     _ -> Ok(User(id: length(users) + 1, name: name))
////   }
//// }
//// ```
////
//// ## Converting to Responses
////
//// Use `error_to_status_code()` and `get_error_message()` to convert errors to HTTP responses:
////
//// ### Convert an error to a response <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_error_response.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// //// Example for the module doc of `dream/http/error`: errors to responses.
////
//// import dream/http/error.{type Error, error_to_status_code, get_error_message}
//// import dream/http/response.{type Response, create_json_response}
//// import gleam/json.{object, string, to_string}
////
//// pub fn user_response(result: Result(String, Error)) -> Response {
////   case result {
////     Ok(name) -> create_json_response(200, user_to_json(name))
////     Error(error) -> create_error_response(error)
////   }
//// }
////
//// fn user_to_json(name: String) -> String {
////   object([#("name", string(name))])
////   |> to_string
//// }
////
//// fn create_error_response(error: Error) -> Response {
////   let error_json = object([#("error", string(get_error_message(error)))])
////   create_json_response(error_to_status_code(error), to_string(error_json))
//// }
//// ```

import dream/http/header.{add_header}
import dream/http/response.{type Response, Response, create_text_response}
import dream_errors.{Failed, Invalid, Retry, Timeout, Unavailable}
import gleam/int.{to_string}
import gleam/option.{Some}

/// Unified error type for Dream applications
///
/// Maps semantic error types to HTTP status codes. Each variant includes
/// a message string for context-specific error details.
///
/// ## Variants
///
/// - `BadRequest`: Client sent invalid data (malformed, missing required fields)
/// - `Unauthorized`: Authentication is required but not provided
/// - `Forbidden`: Authenticated but lacks permission for this action
/// - `NotFound`: Requested resource doesn't exist
/// - `Conflict`: Request clashes with the current state of the resource
/// - `UnprocessableContent`: Valid syntax but fails business logic validation
/// - `InternalServerError`: Unexpected server error (database, external API, etc.)
pub type Error {
  /// 400 Bad Request - Invalid or missing parameter, validation failure
  ///
  /// Use when client sends malformed data, missing required fields,
  /// or syntactically invalid input (e.g., "abc" when expecting integer).
  ///
  /// ## Example
  ///
  /// ### Return BadRequest <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_error_bad_request.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
  ///
  /// ```gleam
  /// //// Example for the doc of `error.BadRequest`.
  ///
  /// import dream/http/error.{type Error, BadRequest}
  ///
  /// pub fn check_signup(email: String, id: Int) -> Result(Nil, Error) {
  ///   case email, id {
  ///     "", _ -> Error(BadRequest("Field 'email' is required"))
  ///     _, id if id < 1 -> Error(BadRequest("ID must be a positive integer"))
  ///     _, _ -> Ok(Nil)
  ///   }
  /// }
  /// ```
  BadRequest(String)

  /// 401 Unauthorized - Authentication required
  ///
  /// Use when request requires valid authentication credentials.
  /// Despite the name, this means "not authenticated" (no valid credentials).
  ///
  /// ## Example
  ///
  /// ### Return Unauthorized <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_error_unauthorized.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
  ///
  /// ```gleam
  /// //// Example for the doc of `error.Unauthorized`.
  ///
  /// import dream/http/error.{type Error, Unauthorized}
  /// import gleam/list.{contains}
  ///
  /// pub fn authenticate(
  ///   token: String,
  ///   valid_tokens: List(String),
  /// ) -> Result(String, Error) {
  ///   case token, contains(valid_tokens, token) {
  ///     "", _ -> Error(Unauthorized("Authentication token required"))
  ///     _, False -> Error(Unauthorized("Invalid or expired token"))
  ///     _, True -> Ok(token)
  ///   }
  /// }
  /// ```
  Unauthorized(String)

  /// 403 Forbidden - Authenticated but not authorized
  ///
  /// Use when user is authenticated but lacks permission for this action.
  /// Unlike Unauthorized, providing credentials won't help.
  ///
  /// ## Example
  ///
  /// ### Return Forbidden <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_error_forbidden.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
  ///
  /// ```gleam
  /// //// Example for the doc of `error.Forbidden`.
  ///
  /// import dream/http/error.{type Error, Forbidden}
  ///
  /// pub fn require_admin(is_admin: Bool) -> Result(Nil, Error) {
  ///   case is_admin {
  ///     True -> Ok(Nil)
  ///     False -> Error(Forbidden("Admin access required"))
  ///   }
  /// }
  ///
  /// pub fn check_post_owner(user_id: Int, author_id: Int) -> Result(Nil, Error) {
  ///   case user_id == author_id {
  ///     True -> Ok(Nil)
  ///     False -> Error(Forbidden("Cannot delete another user's post"))
  ///   }
  /// }
  /// ```
  Forbidden(String)

  /// 404 Not Found - Resource doesn't exist
  ///
  /// Use when requested resource doesn't exist or user shouldn't
  /// know it exists (to hide existence instead of returning 403).
  ///
  /// ## Example
  ///
  /// ### Return NotFound <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_error_not_found.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
  ///
  /// ```gleam
  /// //// Example for the doc of `error.NotFound`.
  ///
  /// import dream/http/error.{type Error, NotFound}
  /// import gleam/int.{to_string}
  /// import gleam/list.{key_find}
  /// import gleam/result.{replace_error}
  ///
  /// pub fn find_user(
  ///   users: List(#(Int, String)),
  ///   id: Int,
  /// ) -> Result(String, Error) {
  ///   key_find(users, id)
  ///   |> replace_error(NotFound("User not found"))
  /// }
  ///
  /// pub fn find_post(
  ///   posts: List(#(Int, String)),
  ///   id: Int,
  /// ) -> Result(String, Error) {
  ///   key_find(posts, id)
  ///   |> replace_error(NotFound(
  ///     "Post with ID " <> to_string(id) <> " does not exist",
  ///   ))
  /// }
  /// ```
  NotFound(String)

  /// 409 Conflict - Request clashes with the current state of the resource
  ///
  /// Use when the request is valid, but the current state of the resource
  /// stops it (e.g., a unique value that is already taken, an edit against
  /// a stale version, or a state change that the current state does not allow).
  ///
  /// ## Example
  ///
  /// ### Return Conflict <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_error_conflict.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
  ///
  /// ```gleam
  /// //// Example for the doc of `error.Conflict`.
  ///
  /// import dream/http/error.{type Error, Conflict}
  /// import gleam/list.{contains}
  ///
  /// pub fn check_email(
  ///   email: String,
  ///   registered: List(String),
  /// ) -> Result(String, Error) {
  ///   case contains(registered, email) {
  ///     True -> Error(Conflict("Email already registered"))
  ///     False -> Ok(email)
  ///   }
  /// }
  ///
  /// pub fn check_version(sent: Int, current: Int) -> Result(Nil, Error) {
  ///   case sent == current {
  ///     True -> Ok(Nil)
  ///     False -> Error(Conflict("The post changed after you loaded it"))
  ///   }
  /// }
  /// ```
  Conflict(String)

  /// 422 Unprocessable Content - Semantic validation failed
  ///
  /// Use when request is syntactically valid but fails business logic
  /// validation (e.g., a start date after the end date, a date in the past).
  ///
  /// ## Example
  ///
  /// ### Return UnprocessableContent <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_error_unprocessable_content.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
  ///
  /// ```gleam
  /// //// Example for the doc of `error.UnprocessableContent`.
  ///
  /// import dream/http/error.{type Error, UnprocessableContent}
  ///
  /// pub fn check_dates(start_date: Int, end_date: Int) -> Result(Nil, Error) {
  ///   case start_date < end_date {
  ///     True -> Ok(Nil)
  ///     False -> Error(UnprocessableContent("Start date must be before end date"))
  ///   }
  /// }
  /// ```
  UnprocessableContent(String)

  /// 500 Internal Server Error - Unexpected error (database, external service, etc)
  ///
  /// Use for unexpected server errors: database failures, external API errors,
  /// filesystem errors, etc. Should be logged for investigation.
  ///
  /// ## Example
  ///
  /// ### Return InternalServerError <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_error_internal_server_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
  ///
  /// ```gleam
  /// //// Example for the doc of `error.InternalServerError`.
  ///
  /// import dream/http/error.{type Error, InternalServerError}
  /// import gleam/result.{replace_error}
  ///
  /// pub fn load_users(
  ///   query_result: Result(List(String), Nil),
  /// ) -> Result(List(String), Error) {
  ///   query_result
  ///   |> replace_error(InternalServerError("Database connection failed"))
  /// }
  ///
  /// pub fn charge(payment_result: Result(Int, Nil)) -> Result(Int, Error) {
  ///   payment_result
  ///   |> replace_error(InternalServerError("External payment API unavailable"))
  /// }
  /// ```
  InternalServerError(String)
}

/// Convert Error to HTTP status code
///
/// Maps each error variant to its corresponding HTTP status code.
/// Use this when building HTTP responses from errors.
///
/// ## Example
///
/// ### Get the status code <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_to_status_code.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `error.to_status_code`.
///
/// import dream/http/error.{NotFound, error_to_status_code, get_error_message}
/// import dream/http/response.{type Response, create_json_response}
/// import gleam/json.{object, string, to_string}
///
/// pub fn not_found_response() -> Response {
///   let not_found = NotFound("User not found")
///   // Returns 404
///   let status = error_to_status_code(not_found)
///   let error_json = object([#("error", string(get_error_message(not_found)))])
///   create_json_response(status, to_string(error_json))
/// }
/// ```
pub fn error_to_status_code(error: Error) -> Int {
  case error {
    BadRequest(_) -> 400
    Unauthorized(_) -> 401
    Forbidden(_) -> 403
    NotFound(_) -> 404
    Conflict(_) -> 409
    UnprocessableContent(_) -> 422
    InternalServerError(_) -> 500
  }
}

/// Extract the error message from an Error
///
/// Returns the message string from any error variant.
/// Useful when building error responses or logging.
///
/// ## Example
///
/// ### Get the message <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_error_message.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `error.get_error_message`.
///
/// import dream/http/error.{BadRequest, error_to_status_code, get_error_message}
/// import gleam/json.{type Json, int, object, string}
///
/// pub fn bad_request_json() -> Json {
///   let bad_request = BadRequest("Invalid email format")
///   // Returns "Invalid email format"
///   let error_message = get_error_message(bad_request)
///
///   // Build JSON error response
///   object([
///     #("error", string(error_message)),
///     #("status", int(error_to_status_code(bad_request))),
///   ])
/// }
/// ```
pub fn get_error_message(error: Error) -> String {
  case error {
    BadRequest(message) -> message
    Unauthorized(message) -> message
    Forbidden(message) -> message
    NotFound(message) -> message
    Conflict(message) -> message
    UnprocessableContent(message) -> message
    InternalServerError(message) -> message
  }
}

/// Maps a shared failure to a public HTTP response. Log its original
/// message and cause separately when needed. Neither is sent to the client.
/// A retry is safe only when the operation did nothing. A known, nonnegative
/// delay is sent as seconds in `Retry-After`, including zero.
///
/// ### Answer a shared error <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/shared_failure.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/error.{shared_error_to_response}
/// import dream/http/response.{type Response}
/// import dream_errors.{type Error}
///
/// pub fn handle_failure(failure: Error(cause)) -> Response {
///   shared_error_to_response(failure)
/// }
/// ```
pub fn shared_error_to_response(
  failure: dream_errors.Error(cause),
) -> Response {
  case failure {
    dream_errors.NotFound(..) -> create_text_response(404, "Not found")
    dream_errors.Conflict(..) -> create_text_response(409, "Conflict")
    Invalid(..) -> create_text_response(422, "Invalid input")
    Unavailable(..) -> create_text_response(503, "Service unavailable")
    Timeout(..) -> create_text_response(504, "Gateway timeout")
    Failed(..) -> create_text_response(500, "Internal server error")
    Retry(after_seconds: delay, ..) -> create_retry_response(delay)
  }
}

fn create_retry_response(delay) {
  let response = create_text_response(503, "Service unavailable")
  case delay {
    Some(seconds) if seconds >= 0 ->
      Response(
        ..response,
        headers: add_header(response.headers, "Retry-After", to_string(seconds)),
      )
    _ -> response
  }
}
