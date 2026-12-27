import dream/errors.{http_error_to_error}
import dream/http/error.{type Error as HttpError}
import dream_errors.{type Error}

pub fn classify_http_failure(failure: HttpError) -> Error(HttpError) {
  http_error_to_error(failure)
}
