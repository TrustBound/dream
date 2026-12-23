//// Streaming guide: Common Pitfalls
////
//// Bad and good streaming code, as shown in the "Common Pitfalls" section of
//// docs/guides/streaming.md. The bad functions compile and run, but they do
//// extra work or hide a missing request body.

import dream/http/request.{
  type BodyReadError, type Request, MalformedBody, Stream,
}
import dream/http/response.{
  type Response, create_stream_response, create_text_response,
}
import dream/http/status.{bad_request, ok}
import gleam/bit_array.{byte_size}
import gleam/int.{to_string}
import gleam/result
import gleam/yielder.{
  type Yielder, empty, from_list, length, prepend, range, to_list, try_fold,
}

// BAD: the stream is read twice
pub fn download_with_line_count(
  _request: Request,
  _context,
  _services,
) -> Response {
  let stream = range(1, 100) |> yielder.map(number_to_line)
  let line_count = length(stream)
  let first_line = "Lines: " <> to_string(line_count) <> "\n"
  let body = prepend(stream, <<first_line:utf8>>)
  create_stream_response(ok, body, "text/plain")
}

// BAD: defeats the purpose of streaming
pub fn send_buffered(stream: Yielder(BitArray)) -> Response {
  let all_chunks = to_list(stream)
  create_stream_response(ok, from_list(all_chunks), "text/plain")
}

// GOOD: keep it lazy
pub fn send_lazy(stream: Yielder(BitArray)) -> Response {
  create_stream_response(ok, stream, "text/plain")
}

// BAD: a buffered body becomes an empty upload
pub fn upload_without_check(request: Request, _context, _services) -> Response {
  let stream = case request.body {
    Stream(stream) -> stream
    _ -> empty()
  }
  save_stream(stream)
}

// GOOD: reject a body that is not a stream
pub fn upload_with_check(request: Request, _context, _services) -> Response {
  case request.body {
    Stream(stream) -> save_stream(stream)
    _ -> create_text_response(bad_request, "Expected streaming upload")
  }
}

fn number_to_line(number: Int) -> BitArray {
  let line = "Line " <> to_string(number) <> "\n"
  <<line:utf8>>
}

fn save_stream(stream: Yielder(Result(BitArray, BodyReadError))) -> Response {
  case try_fold(stream, 0, add_chunk_size) {
    Ok(total_bytes) ->
      create_text_response(ok, "Saved " <> to_string(total_bytes) <> " bytes")
    // The connection broke before the end of the body
    Error(MalformedBody) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}

fn add_chunk_size(
  total_bytes: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, BodyReadError) {
  use chunk <- result.map(item)
  total_bytes + byte_size(chunk)
}
