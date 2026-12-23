//// Example for the module doc of `dream/http/error`: errors to responses.

import dream/http/error.{type Error, error_to_status_code, get_error_message}
import dream/http/response.{type Response, create_json_response}
import gleam/json.{object, string, to_string}

pub fn user_response(result: Result(String, Error)) -> Response {
  case result {
    Ok(name) -> create_json_response(200, user_to_json(name))
    Error(error) -> create_error_response(error)
  }
}

fn user_to_json(name: String) -> String {
  object([#("name", string(name))])
  |> to_string
}

fn create_error_response(error: Error) -> Response {
  let error_json = object([#("error", string(get_error_message(error)))])
  create_json_response(error_to_status_code(error), to_string(error_json))
}
