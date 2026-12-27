import dream/http/request.{
  type Request, InvalidUtf8, MalformedBody, ReadFailed, get_body_as_string,
}
import dream/http/response.{type Response, create_json_response}
import dream/http/status.{bad_request, created}
import dream/http/validation.{type ValidationError, validate_json}
import gleam/dynamic/decode.{type Decoder, success}
import gleam/json.{type Json, array, nullable, object, to_string}
import gleam/option.{type Option}

pub type CreatePost {
  CreatePost(title: String, body: String, published: Bool)
}

pub fn create_post(request: Request, _context, _services) -> Response {
  case get_body_as_string(request) {
    Ok(body) -> create_post_from_json(body)
    Error(InvalidUtf8) | Error(ReadFailed(MalformedBody)) ->
      create_json_response(bad_request, not_text_json())
  }
}

fn post_decoder() -> Decoder(CreatePost) {
  use title <- decode.field("title", decode.string)
  use body <- decode.field("body", decode.string)
  use published <- decode.field("published", decode.bool)
  success(CreatePost(title, body, published))
}

fn create_post_from_json(body: String) -> Response {
  case validate_json(body, post_decoder()) {
    Ok(post) -> {
      // Valid post data - proceed with business logic
      create_json_response(created, post_to_json(post))
    }

    Error(validation_errors) -> {
      // One object for each field that failed
      let errors_json =
        object([
          #("errors", array(validation_errors, validation_error_to_json)),
        ])
      create_json_response(bad_request, to_string(errors_json))
    }
  }
}

fn validation_error_to_json(validation_error: ValidationError) -> Json {
  object([
    #("error", json.string(validation_error.message)),
    #("field", format_field_as_json(validation_error.field)),
  ])
}

fn post_to_json(post: CreatePost) -> String {
  object([
    #("title", json.string(post.title)),
    #("body", json.string(post.body)),
    #("published", json.bool(post.published)),
  ])
  |> to_string
}

fn format_field_as_json(field: Option(String)) -> Json {
  nullable(field, json.string)
}

fn not_text_json() -> String {
  object([#("error", json.string("Request body is not text"))])
  |> to_string
}
