//// Request data controller
////
//// Reads the data of a request: a path parameter, the query string, a JSON
//// body that is checked field by field, and a form. Each failure becomes a
//// 400 response that says what is wrong.

import dream/context.{type EmptyContext}
import dream/http/api.{
  type Request, type Response, type ValidationError, get_optional_field,
  require_field, require_form, require_int, validate_json,
}
import dream/http/request.{
  InvalidUtf8, ReadFailed, get_body_as_string, get_query_param,
}
import dream/http/response.{create_json_response, create_text_response}
import dream/http/status.{bad_request, created, ok}
import dream/router.{type EmptyServices}
import gleam/dynamic/decode.{type Decoder, field, success}
import gleam/int
import gleam/json.{type Json, array, nullable, object}
import gleam/option.{None, Some, unwrap}
import gleam/result.{try}
import utilities/response_helpers.{handle_error}

/// The JSON body of POST /signups
pub type Signup {
  /// The fields decoded from a registration request.
  Signup(name: String, email: String, age: Int)
}

/// GET /users/:id: the id must be a whole number
///
/// ```gleam
/// import controllers/request_data_controller.{show_user}
///
/// pub fn handle_request(request, context, services) {
///   show_user(request, context, services)
/// }
/// ```
pub fn show_user(
  request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  case require_int(request, "id") {
    Ok(id) -> create_text_response(ok, "User " <> int.to_string(id))
    Error(error) -> handle_error(error)
  }
}

/// GET /search?q=...: the q parameter is required
///
/// ```gleam
/// import controllers/request_data_controller.{search}
///
/// pub fn handle_request(request, context, services) {
///   search(request, context, services)
/// }
/// ```
pub fn search(
  request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  case get_query_param(request.query, "q") {
    Some(term) -> create_text_response(ok, "Results for " <> term)
    None ->
      create_text_response(
        bad_request,
        "Bad Request: the q parameter is missing",
      )
  }
}

/// POST /signups: a JSON body with name, email and age
///
/// ```gleam
/// import controllers/request_data_controller.{create_signup}
///
/// pub fn handle_request(request, context, services) {
///   create_signup(request, context, services)
/// }
/// ```
pub fn create_signup(
  request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  case get_body_as_string(request) {
    Ok(body) -> signup_from_json(body)
    Error(ReadFailed(_)) ->
      create_text_response(
        bad_request,
        "Bad Request: the body could not be read",
      )
    Error(InvalidUtf8) ->
      create_text_response(bad_request, "Bad Request: the body is not text")
  }
}

/// POST /contact: a form with a required email and an optional topic
///
/// ```gleam
/// import controllers/request_data_controller.{create_contact}
///
/// pub fn handle_request(request, context, services) {
///   create_contact(request, context, services)
/// }
/// ```
pub fn create_contact(
  request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  let contact = {
    use form <- try(require_form(request))
    use email <- try(require_field(form, "email"))
    let topic = unwrap(get_optional_field(form, "topic"), "general")
    Ok(#(email, topic))
  }

  case contact {
    Ok(#(email, topic)) ->
      create_text_response(ok, "Thanks, " <> email <> ". Topic: " <> topic)
    Error(error) -> handle_error(error)
  }
}

fn signup_decoder() -> Decoder(Signup) {
  use name <- field("name", decode.string)
  use email <- field("email", decode.string)
  use age <- field("age", decode.int)
  success(Signup(name:, email:, age:))
}

fn signup_from_json(body: String) -> Response {
  case validate_json(body, signup_decoder()) {
    Ok(signup) -> create_json_response(created, signup_to_json(signup))
    Error(validation_errors) ->
      create_json_response(bad_request, errors_to_json(validation_errors))
  }
}

fn signup_to_json(signup: Signup) -> String {
  object([
    #("name", json.string(signup.name)),
    #("email", json.string(signup.email)),
    #("age", json.int(signup.age)),
  ])
  |> json.to_string
}

// One entry for each field that failed, so the client can fix them all at once
fn errors_to_json(validation_errors: List(ValidationError)) -> String {
  object([
    #("errors", array(validation_errors, validation_error_to_json)),
  ])
  |> json.to_string
}

fn validation_error_to_json(validation_error: ValidationError) -> Json {
  object([
    #("field", nullable(validation_error.field, json.string)),
    #("message", json.string(validation_error.message)),
  ])
}
