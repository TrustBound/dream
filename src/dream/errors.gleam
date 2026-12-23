//// Convert Dream failures into the common error vocabulary.
//// The original value remains available through dream_errors.get_cause.

import dream/http/error.{
  type Error as HttpError, BadRequest, Conflict, Forbidden, InternalServerError,
  NotFound, Unauthorized, UnprocessableContent, get_error_message,
}
import dream/http/request.{type BodyTextError, InvalidUtf8, ReadFailed}
import dream/servers/mist/sse.{type EventError}
import dream/servers/mist/websocket.{type SendError, SendFailed}
import dream/services/broadcaster.{type CountError}
import dream_errors.{type Error, Failed, Invalid, Unavailable}
import glisten/socket.{Closed, Timeout}

/// Classify an HTTP failure while keeping its status and message.
///
/// ### Classify a failure <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_error_http.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/errors.{http_error_to_error}
/// import dream/http/error.{type Error as HttpError}
/// import dream_errors.{type Error}
///
/// pub fn classify_http_failure(failure: HttpError) -> Error(HttpError) {
///   http_error_to_error(failure)
/// }
/// ```
pub fn http_error_to_error(reason: HttpError) -> Error(HttpError) {
  let message = get_error_message(reason)
  http_failure_to_error(reason, message)
}

/// Distinguish malformed input from a failure while reading the stream.
///
/// ### Classify a failure <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_error_body_text.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/errors.{body_text_error_to_error}
/// import dream/http/request.{type BodyTextError}
/// import dream_errors.{type Error}
///
/// pub fn classify_body_text_failure(
///   failure: BodyTextError,
/// ) -> Error(BodyTextError) {
///   body_text_error_to_error(failure)
/// }
/// ```
pub fn body_text_error_to_error(reason: BodyTextError) -> Error(BodyTextError) {
  case reason {
    InvalidUtf8 -> Invalid("Request body is not valid UTF-8", reason)
    ReadFailed(_) -> Failed("Request body could not be read", reason)
  }
}

/// Retain the reason for a failed WebSocket frame.
///
/// ### Classify a failure <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_error_send.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/errors.{send_error_to_error}
/// import dream/servers/mist/websocket.{type SendError}
/// import dream_errors.{type Error}
///
/// pub fn classify_send_failure(failure: SendError) -> Error(SendError) {
///   send_error_to_error(failure)
/// }
/// ```
pub fn send_error_to_error(reason: SendError) -> Error(SendError) {
  case reason {
    SendFailed(Closed) -> Unavailable("WebSocket closed", reason)
    SendFailed(Timeout) ->
      dream_errors.Timeout("WebSocket write timed out", reason)
    SendFailed(_) -> Failed("WebSocket write failed", reason)
  }
}

/// Report an unavailable event stream to the caller.
///
/// ### Classify a failure <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_error_event.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/errors.{event_error_to_error}
/// import dream/servers/mist/sse.{type EventError}
/// import dream_errors.{type Error}
///
/// pub fn classify_event_failure(failure: EventError) -> Error(EventError) {
///   event_error_to_error(failure)
/// }
/// ```
pub fn event_error_to_error(reason: EventError) -> Error(EventError) {
  Unavailable("Event stream write failed", reason)
}

/// Report an expired count request to the caller.
///
/// ### Classify a failure <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_error_count.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/errors.{count_error_to_error}
/// import dream/services/broadcaster.{type CountError}
/// import dream_errors.{type Error}
///
/// pub fn classify_count_failure(failure: CountError) -> Error(CountError) {
///   count_error_to_error(failure)
/// }
/// ```
pub fn count_error_to_error(reason: CountError) -> Error(CountError) {
  dream_errors.Timeout("Subscriber count timed out", reason)
}

fn http_failure_to_error(
  reason: HttpError,
  message: String,
) -> Error(HttpError) {
  case reason {
    NotFound(_) -> dream_errors.NotFound(message, reason)
    Conflict(_) -> dream_errors.Conflict(message, reason)
    BadRequest(_) | UnprocessableContent(_) | Forbidden(_) | Unauthorized(_) ->
      Invalid(message, reason)
    InternalServerError(_) -> Failed(message, reason)
  }
}
