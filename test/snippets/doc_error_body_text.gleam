import dream/errors.{body_text_error_to_error}
import dream/http/request.{type BodyTextError}
import dream_errors.{type Error}

pub fn classify_body_text_failure(
  failure: BodyTextError,
) -> Error(BodyTextError) {
  body_text_error_to_error(failure)
}
