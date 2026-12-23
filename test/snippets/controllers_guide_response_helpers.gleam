import dream/http/api.{
  type Response, bad_request, conflict, create_json_response, forbidden,
  internal_server_error, not_found, unauthorized, unprocessable_content,
}
import dream/http/error.{
  type Error, BadRequest, Conflict, Forbidden, InternalServerError, NotFound,
  Unauthorized, UnprocessableContent,
}
import gleam/json.{object, string, to_string}

pub fn handle_error(failure: Error) -> Response {
  case failure {
    BadRequest(message) ->
      create_json_response(bad_request, error_json(message))
    Unauthorized(_message) ->
      create_json_response(unauthorized, error_json("Unauthorized"))
    Forbidden(_message) ->
      create_json_response(forbidden, error_json("Forbidden"))
    NotFound(message) -> create_json_response(not_found, error_json(message))
    Conflict(message) -> create_json_response(conflict, error_json(message))
    UnprocessableContent(message) ->
      create_json_response(unprocessable_content, error_json(message))
    InternalServerError(_message) ->
      create_json_response(
        internal_server_error,
        error_json("Internal server error"),
      )
  }
}

fn error_json(message: String) -> String {
  object([#("error", string(message))])
  |> to_string()
}
