//// Example for the doc of `error.to_status_code`.

import dream/http/error.{NotFound, error_to_status_code, get_error_message}
import dream/http/response.{type Response, create_json_response}
import gleam/json.{object, string, to_string}

pub fn not_found_response() -> Response {
  let not_found = NotFound("User not found")
  // Returns 404
  let status = error_to_status_code(not_found)
  let error_json = object([#("error", string(get_error_message(not_found)))])
  create_json_response(status, to_string(error_json))
}
