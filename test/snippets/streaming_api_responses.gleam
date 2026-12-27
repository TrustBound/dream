//// Streaming API reference: streaming responses
////
//// A download that streams bytes, a buffered and a streamed report, and an
//// upload controller that handles stream errors.

import dream/http/request.{type BodyReadError, type Request, Stream}
import dream/http/response.{
  type Response, create_stream_response, create_text_response,
}
import dream/http/status.{bad_request, ok, unprocessable_content}
import gleam/bit_array.{byte_size}
import gleam/int
import gleam/result.{is_ok, map_error, try}
import gleam/string
import gleam/yielder.{type Yielder, range, take, try_fold}

pub type UploadError {
  InvalidChunk
  UploadBroke(BodyReadError)
}

pub fn download(_request: Request, _context, _services) -> Response {
  let stream =
    range(1, 1000)
    |> yielder.map(int_to_byte)

  create_stream_response(ok, stream, "application/octet-stream")
}

pub fn create_buffered_report(line_count: Int) -> Response {
  // Builds the whole report in memory before the response is sent
  let report = string.repeat("report line\n", line_count)
  create_text_response(ok, report)
}

pub fn create_streamed_report(line_count: Int) -> Response {
  // Builds each line only when the client is ready for it
  let stream =
    yielder.repeat(<<"report line\n":utf8>>)
    |> take(line_count)
  create_stream_response(ok, stream, "text/plain")
}

pub fn upload(request: Request, _context, _services) -> Response {
  case request.body {
    Stream(stream) -> respond_to_upload(stream)
    _ -> create_text_response(bad_request, "Expected streaming upload")
  }
}

fn int_to_byte(number: Int) -> BitArray {
  <<number:8>>
}

fn respond_to_upload(
  stream: Yielder(Result(BitArray, BodyReadError)),
) -> Response {
  case process_stream_safely(stream) {
    Ok(message) -> create_text_response(ok, message)
    Error(InvalidChunk) ->
      create_text_response(unprocessable_content, "Upload must be UTF-8 text")
    Error(UploadBroke(_read_error)) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}

fn process_stream_safely(
  stream: Yielder(Result(BitArray, BodyReadError)),
) -> Result(String, UploadError) {
  stream
  |> try_fold(0, validate_and_add_chunk_size)
  |> result.map(format_total_bytes_message)
}

// An Error item means that the connection broke before the end of the body
fn validate_and_add_chunk_size(
  total: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, UploadError) {
  use chunk <- try(map_error(item, UploadBroke))
  case is_valid_chunk(chunk) {
    True -> Ok(total + byte_size(chunk))
    False -> Error(InvalidChunk)
  }
}

fn is_valid_chunk(chunk: BitArray) -> Bool {
  is_ok(bit_array.to_string(chunk))
}

fn format_total_bytes_message(total: Int) -> String {
  "Processed " <> int.to_string(total) <> " bytes"
}
