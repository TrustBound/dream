//// Example for the doc of `error.get_error_message`.

import dream/http/error.{BadRequest, error_to_status_code, get_error_message}
import gleam/json.{type Json, int, object, string}

pub fn bad_request_json() -> Json {
  let bad_request = BadRequest("Invalid email format")
  // Returns "Invalid email format"
  let error_message = get_error_message(bad_request)

  // Build JSON error response
  object([
    #("error", string(error_message)),
    #("status", int(error_to_status_code(bad_request))),
  ])
}
