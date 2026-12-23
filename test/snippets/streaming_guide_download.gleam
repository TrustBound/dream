//// Streaming guide: Basic Streaming Response
////
//// A controller that streams 1000 lines, as shown in docs/guides/streaming.md.

import dream/http/request.{type Request}
import dream/http/response.{type Response, create_stream_response}
import dream/http/status.{ok}
import gleam/int.{to_string}
import gleam/yielder.{map, range}

pub fn download(_request: Request, _context, _services) -> Response {
  let stream =
    range(1, 1000)
    |> map(number_to_line)

  create_stream_response(ok, stream, "text/plain")
}

fn number_to_line(number: Int) -> BitArray {
  let line = "Line " <> to_string(number) <> "\n"
  <<line:utf8>>
}
