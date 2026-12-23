import dream/errors.{count_error_to_error}
import dream/services/broadcaster.{type CountError}
import dream_errors.{type Error}

pub fn classify_count_failure(failure: CountError) -> Error(CountError) {
  count_error_to_error(failure)
}
