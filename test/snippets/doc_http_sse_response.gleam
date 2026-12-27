//// Example for the doc of `response.sse_response`.

import dream/http/response.{type Response, create_sse_response}
import dream/http/status.{ok}
import gleam/yielder.{from_list}

pub fn events() -> Response {
  let stream = from_list([<<"data: hello\n\n":utf8>>])
  // Headers: Content-Type: text/event-stream, Cache-Control: no-cache,
  // Connection: keep-alive
  create_sse_response(ok, stream, "text/event-stream")
}
