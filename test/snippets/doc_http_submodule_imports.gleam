// Just status codes
import dream/http/status.{bad_request, not_found}

// Just error type
import dream/http/error.{type Error, NotFound}

pub fn error_status(http_error: Error) -> Int {
  case http_error {
    NotFound(_) -> not_found
    _ -> bad_request
  }
}
