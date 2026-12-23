import dream/errors.{send_error_to_error}
import dream/servers/mist/websocket.{type SendError}
import dream_errors.{type Error}

pub fn classify_send_failure(failure: SendError) -> Error(SendError) {
  send_error_to_error(failure)
}
