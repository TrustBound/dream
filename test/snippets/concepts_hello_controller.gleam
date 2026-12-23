//// Concepts: a controller module with two actions

import dream/context.{type EmptyContext}
import dream/http/api.{
  type Request, type Response, create_text_response, require_string,
}
import dream/http/error.{error_to_status_code, get_error_message}
import dream/http/status.{ok}
import dream/router.{type EmptyServices}
import gleam/result

pub fn greet_world(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_text_response(ok, "Hello, World!")
}

pub fn greet_person(
  request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  let result = {
    use name <- result.try(require_string(request, "name"))
    Ok(name)
  }

  case result {
    Ok(name) -> create_text_response(ok, "Hello, " <> name <> "!")
    Error(failure) ->
      create_text_response(
        error_to_status_code(failure),
        get_error_message(failure),
      )
  }
}
