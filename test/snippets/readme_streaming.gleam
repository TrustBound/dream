//// README: Streaming responses
////
//// A controller that streams a log as chunks, as shown in the root README.

import dream/http/api.{create_stream_response, ok}
import gleam/bit_array.{from_string}
import gleam/yielder.{type Yielder, from_list, map}

pub type Services {
  Services(log_store: List(String))
}

pub fn download_log(_request, _context, services: Services) {
  let stream = make_log_stream(services.log_store)
  create_stream_response(ok, stream, "text/plain")
}

fn make_log_stream(lines: List(String)) -> Yielder(BitArray) {
  from_list(lines)
  |> map(fn(line) { from_string(line <> "\n") })
}
