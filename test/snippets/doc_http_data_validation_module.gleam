//// Example for the module doc of `dream/http/validation`.

import dream/http/request.{
  type Request, InvalidUtf8, MalformedBody, ReadFailed, get_body_as_string,
}
import dream/http/response.{type Response, create_json_response}
import dream/http/status.{bad_request, created}
import dream/http/validation.{type ValidationError, validate_json}
import gleam/dynamic/decode.{type Decoder, field, success}
import gleam/json.{array, object, to_string}
import gleam/list.{map}

pub type CreateUser {
  CreateUser(name: String, email: String, age: Int)
}

pub fn create(request: Request, _context, _services) -> Response {
  case get_body_as_string(request) {
    Ok(body) -> create_from_json(body)
    Error(InvalidUtf8) | Error(ReadFailed(MalformedBody)) ->
      create_json_response(bad_request, error_json("Request body is not text"))
  }
}

fn user_decoder() -> Decoder(CreateUser) {
  use name <- field("name", decode.string)
  use email <- field("email", decode.string)
  use age <- field("age", decode.int)
  success(CreateUser(name, email, age))
}

fn create_from_json(body: String) -> Response {
  let validation_result = validate_json(body, user_decoder())

  case validation_result {
    Ok(user) -> create_json_response(created, user_to_json(user))
    Error(validation_errors) ->
      create_validation_error_response(validation_errors)
  }
}

// One message for each field that failed
fn create_validation_error_response(
  validation_errors: List(ValidationError),
) -> Response {
  let messages = map(validation_errors, error_message)
  create_json_response(
    bad_request,
    to_string(object([#("errors", array(messages, json.string))])),
  )
}

fn error_message(validation_error: ValidationError) -> String {
  validation_error.message
}

fn user_to_json(user: CreateUser) -> String {
  object([
    #("name", json.string(user.name)),
    #("email", json.string(user.email)),
    #("age", json.int(user.age)),
  ])
  |> to_string
}

fn error_json(message: String) -> String {
  to_string(object([#("error", json.string(message))]))
}
