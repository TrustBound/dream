//// What the app answers when a request to OpenSearch fails

import dream/http/response.{type Response, create_json_response}
import dream/http/status
import dream_opensearch/client.{
  type OpenSearchError, InvalidResponseBody, InvalidUrl, NoRecording, Rejected,
  TimedOut, Unavailable, describe_error,
}
import gleam/io.{println_error}
import notes/views.{format_error_json}

const bad_gateway = 502

/// The status for a failed request to OpenSearch:
///
/// - 503 when OpenSearch did not answer. The client can try again later.
/// - 502 when OpenSearch answered with an error or with a body we cannot
///   read, or a test has no recording for the request.
/// - 500 when the app has a wrong OpenSearch URL.
///
/// ```gleam
/// import notes/search_failure.{status}
///
/// pub fn preview(error) {
///   status(error)
/// }
/// ```
pub fn status(error: OpenSearchError) -> Int {
  case error {
    Unavailable(..) | TimedOut(..) -> status.service_unavailable
    Rejected(..) | InvalidResponseBody(..) | NoRecording(..) -> bad_gateway
    InvalidUrl(..) -> status.internal_server_error
  }
}

/// Logs the error for the operator, and answers the client with `status`.
/// The body does not show the error: it can hold the answer of OpenSearch.
///
/// ```gleam
/// import notes/search_failure.{result_to_response}
///
/// pub fn preview(error) {
///   result_to_response(error)
/// }
/// ```
pub fn result_to_response(error: OpenSearchError) -> Response {
  println_error(describe_error(error))
  let code = status(error)
  create_json_response(code, format_error_json(message(code)))
}

/// Logs a search answer that the app cannot read, and answers 502
///
/// ```gleam
/// import notes/search_failure.{create_unexpected_answer_response}
///
/// pub fn preview() {
///   create_unexpected_answer_response("Invalid field")
/// }
/// ```
pub fn create_unexpected_answer_response(reason: String) -> Response {
  println_error("Cannot read the OpenSearch answer: " <> reason)
  create_json_response(bad_gateway, format_error_json(message(bad_gateway)))
}

fn message(code: Int) -> String {
  case code {
    503 -> "Search is unavailable. Try again later."
    _ -> "Search failed."
  }
}
