//// Lesson 2: reading a path parameter with require_int

import dream/http/api.{
  type Request, type Response, create_text_response, ok, require_int,
}
import dream/http/error.{error_to_status_code, get_error_message}
import gleam/int.{to_string}
import gleam/result

pub fn show(
  request: Request,
  _context: context,
  _services: services,
) -> Response {
  let result = {
    use id <- result.try(require_int(request, "id"))
    Ok("User " <> to_string(id))
  }

  case result {
    Ok(body) -> create_text_response(ok, body)
    Error(failure) ->
      create_text_response(
        error_to_status_code(failure),
        get_error_message(failure),
      )
  }
}
