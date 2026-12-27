//// Concepts: validation and response building stay separate

import dream/http/api.{
  type Request, type Response, create_json_response, validate_json,
}
import dream/http/request.{
  InvalidUtf8, MalformedBody, ReadFailed, get_body_as_string,
}
import dream/http/status.{bad_request, created}
import dream/http/validation.{type ValidationError}
import gleam/dynamic/decode.{type Decoder, field, success}
import gleam/erlang/process.{type Subject, send}
import gleam/json.{array, object, to_string}
import gleam/list.{map}

pub type Note {
  Note(title: String)
}

pub type Services {
  Services(notes: Subject(Note))
}

pub fn create_note(
  request: Request,
  _context: context,
  services: Services,
) -> Response {
  case get_body_as_string(request) {
    Ok(body) -> create_from_body(services, body)
    Error(InvalidUtf8) | Error(ReadFailed(MalformedBody)) ->
      create_json_response(
        bad_request,
        message_json("Request body is not text"),
      )
  }
}

fn create_from_body(services: Services, body: String) -> Response {
  let decoder = note_decoder()
  case validate_json(body, decoder) {
    Ok(data) -> create_with_data(services, data)
    Error(failure) -> create_json_response(bad_request, error_json(failure))
  }
}

fn note_decoder() -> Decoder(Note) {
  use title <- field("title", decode.string)
  success(Note(title: title))
}

fn create_with_data(services: Services, note: Note) -> Response {
  send(services.notes, note)
  create_json_response(
    created,
    to_string(object([#("title", json.string(note.title))])),
  )
}

// One message for each field that failed
fn error_json(errors: List(ValidationError)) -> String {
  object([
    #("errors", array(map(errors, error_message), json.string)),
  ])
  |> to_string()
}

fn error_message(failure: ValidationError) -> String {
  failure.message
}

fn message_json(message: String) -> String {
  object([#("error", json.string(message))])
  |> to_string()
}
