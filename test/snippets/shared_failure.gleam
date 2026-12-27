import dream/http/error.{shared_error_to_response}
import dream/http/response.{type Response}
import dream_errors.{type Error}

pub fn handle_failure(failure: Error(cause)) -> Response {
  shared_error_to_response(failure)
}
