import dream/errors.{event_error_to_error}
import dream/servers/mist/sse.{type EventError}
import dream_errors.{type Error}

pub fn classify_event_failure(failure: EventError) -> Error(EventError) {
  event_error_to_error(failure)
}
