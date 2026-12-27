//// JSON validation with structured error messages
////
//// Guide: [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html).
////
//// Validate and decode JSON request bodies with detailed error information.
//// Validation is kept separate from response building - controllers
//// decide how to handle validation errors.
////
//// ## Quick Example
////
//// ### Validate a JSON body <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_validation_module.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// //// Example for the module doc of `dream/http/validation`.
////
//// import dream/http/request.{
////   type Request, InvalidUtf8, MalformedBody, ReadFailed, get_body_as_string,
//// }
//// import dream/http/response.{type Response, create_json_response}
//// import dream/http/status.{bad_request, created}
//// import dream/http/validation.{type ValidationError, validate_json}
//// import gleam/dynamic/decode.{type Decoder, field, success}
//// import gleam/json.{array, object, to_string}
//// import gleam/list.{map}
////
//// pub type CreateUser {
////   CreateUser(name: String, email: String, age: Int)
//// }
////
//// pub fn create(request: Request, _context, _services) -> Response {
////   case get_body_as_string(request) {
////     Ok(body) -> create_from_json(body)
////     Error(InvalidUtf8) | Error(ReadFailed(MalformedBody)) ->
////       create_json_response(bad_request, error_json("Request body is not text"))
////   }
//// }
////
//// fn user_decoder() -> Decoder(CreateUser) {
////   use name <- field("name", decode.string)
////   use email <- field("email", decode.string)
////   use age <- field("age", decode.int)
////   success(CreateUser(name, email, age))
//// }
////
//// fn create_from_json(body: String) -> Response {
////   let validation_result = validate_json(body, user_decoder())
////
////   case validation_result {
////     Ok(user) -> create_json_response(created, user_to_json(user))
////     Error(validation_errors) ->
////       create_validation_error_response(validation_errors)
////   }
//// }
////
//// // One message for each field that failed
//// fn create_validation_error_response(
////   validation_errors: List(ValidationError),
//// ) -> Response {
////   let messages = map(validation_errors, error_message)
////   create_json_response(
////     bad_request,
////     to_string(object([#("errors", array(messages, json.string))])),
////   )
//// }
////
//// fn error_message(validation_error: ValidationError) -> String {
////   validation_error.message
//// }
////
//// fn user_to_json(user: CreateUser) -> String {
////   object([
////     #("name", json.string(user.name)),
////     #("email", json.string(user.email)),
////     #("age", json.int(user.age)),
////   ])
////   |> to_string
//// }
////
//// fn error_json(message: String) -> String {
////   to_string(object([#("error", json.string(message))]))
//// }
//// ```
////
//// ## Error Handling
////
//// `validate_json` gives a list with one `ValidationError` for each field
//// that failed, in the order of the decoder. Each one provides detailed
//// information about what went wrong:
//// - `message`: Human-readable error message
//// - `field`: The JSON field that failed (if applicable)
//// - `expected`: What type was expected
//// - `found`: What type was actually found
////
//// `validate_json` takes text. A request body can also be `Bytes` or a
//// `Stream`, so read it with `request.get_body_as_string` first, as the example
//// does. When one `BadRequest` with the message is enough, use
//// `params.require_json`: it reads the body, parses it and decodes it in one
//// call.

import gleam/dynamic/decode.{type Decoder}
import gleam/json.{
  UnableToDecode, UnexpectedByte, UnexpectedEndOfInput, UnexpectedSequence,
  parse,
}
import gleam/list.{map}
import gleam/option.{type Option, None, Some}
import gleam/result.{map_error}
import gleam/string.{join}

/// Validation error with field-level details
///
/// Provides detailed information about JSON validation failures,
/// including the specific field that failed and what was expected vs. found.
///
/// ## Fields
///
/// - `message`: Complete error message suitable for logging or user display
/// - `field`: The JSON path to the field that failed (e.g., "user.email")
/// - `expected`: The expected type (e.g., "String", "Int")
/// - `found`: The actual type found (e.g., "Null", "Bool")
///
/// ## Example
///
/// ### A validation error <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_validation_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `validation.ValidationError`.
///
/// import dream/http/validation.{type ValidationError, ValidationError}
/// import gleam/option.{Some}
///
/// pub fn email_error() -> ValidationError {
///   // Example error when expecting string but got number
///   ValidationError(
///     message: "Expected String but found Int at user.email",
///     field: Some("user.email"),
///     expected: Some("String"),
///     found: Some("Int"),
///   )
/// }
/// ```
pub type ValidationError {
  /// Identify the invalid field and explain the validation failure.
  ValidationError(
    message: String,
    field: Option(String),
    expected: Option(String),
    found: Option(String),
  )
}

/// Validate and decode JSON request body
///
/// Parses JSON string and decodes it using the provided decoder.
/// Returns the decoded data, or every validation error. A decode failure
/// gives one `ValidationError` for each decode error, in the order of the
/// decoder, so a body with two wrong fields gives two errors. A JSON syntax
/// error gives a list with that one error.
///
/// This function is generic over the return type - use `gleam/dynamic/decode`
/// to define decoders for your types.
///
/// ## Example
///
/// ### Create a post from JSON <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_validate_json.gleam#L1-L53"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/request.{
///   type Request, InvalidUtf8, MalformedBody, ReadFailed, get_body_as_string,
/// }
/// import dream/http/response.{type Response, create_json_response}
/// import dream/http/status.{bad_request, created}
/// import dream/http/validation.{type ValidationError, validate_json}
/// import gleam/dynamic/decode.{type Decoder, success}
/// import gleam/json.{type Json, array, nullable, object, to_string}
/// import gleam/option.{type Option}
///
/// pub type CreatePost {
///   CreatePost(title: String, body: String, published: Bool)
/// }
///
/// pub fn create_post(request: Request, _context, _services) -> Response {
///   case get_body_as_string(request) {
///     Ok(body) -> create_post_from_json(body)
///     Error(InvalidUtf8) | Error(ReadFailed(MalformedBody)) ->
///       create_json_response(bad_request, not_text_json())
///   }
/// }
///
/// fn post_decoder() -> Decoder(CreatePost) {
///   use title <- decode.field("title", decode.string)
///   use body <- decode.field("body", decode.string)
///   use published <- decode.field("published", decode.bool)
///   success(CreatePost(title, body, published))
/// }
///
/// fn create_post_from_json(body: String) -> Response {
///   case validate_json(body, post_decoder()) {
///     Ok(post) -> {
///       // Valid post data - proceed with business logic
///       create_json_response(created, post_to_json(post))
///     }
///
///     Error(validation_errors) -> {
///       // One object for each field that failed
///       let errors_json =
///         object([
///           #("errors", array(validation_errors, validation_error_to_json)),
///         ])
///       create_json_response(bad_request, to_string(errors_json))
///     }
///   }
/// }
///
/// fn validation_error_to_json(validation_error: ValidationError) -> Json {
///   object([
///     #("error", json.string(validation_error.message)),
///     #("field", format_field_as_json(validation_error.field)),
///   ])
/// }
/// ```
///
/// ## Error Cases
///
/// - Invalid JSON syntax: one error with parse details
/// - Missing required field: an error with the field path, for each field
/// - Wrong type: an error with expected vs. found types, for each field
/// - Invalid enum value: an error with validation details
///
/// Guide: [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html).
pub fn validate_json(
  body: String,
  decoder: Decoder(decoded_type),
) -> Result(decoded_type, List(ValidationError)) {
  parse(body, decoder)
  |> map_error(json_error_to_validation)
}

fn json_error_to_validation(
  json_error: json.DecodeError,
) -> List(ValidationError) {
  case json_error {
    UnableToDecode(errors) -> map(errors, format_single_decode_error)
    UnexpectedEndOfInput -> [
      create_syntax_error("Unexpected end of JSON input"),
    ]
    UnexpectedByte(byte) -> [create_syntax_error("Unexpected byte: " <> byte)]
    UnexpectedSequence(sequence) -> [
      create_syntax_error("Unexpected sequence: " <> sequence),
    ]
  }
}

fn create_syntax_error(message: String) -> ValidationError {
  ValidationError(message: message, field: None, expected: None, found: None)
}

fn format_single_decode_error(error: decode.DecodeError) -> ValidationError {
  let decode.DecodeError(expected, found, path) = error
  let field_path = join(path, ".")

  ValidationError(
    message: "Expected "
      <> expected
      <> " but found "
      <> found
      <> " at "
      <> field_path,
    field: Some(field_path),
    expected: Some(expected),
    found: Some(found),
  )
}
