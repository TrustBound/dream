//// Streaming guide: request and response types
////
//// Response bodies, a stream response builder and the streaming request
//// fields, as shown in docs/guides/streaming.md.

import dream/http/request.{type BodyReadError, type Request, Request}
import dream/http/response.{
  type Response, type ResponseBody, Bytes, File, Stream, Text, Upgrade,
  create_stream_response,
}
import dream/http/status.{ok}
import gleam/bit_array.{byte_size}
import gleam/int.{to_string}
import gleam/yielder.{type Yielder}

// Buffered text response: the entire response is in memory
pub fn create_text_body() -> ResponseBody {
  Text("Hello, World!")
}

// Buffered binary response: the entire file is in memory
pub fn create_bytes_body(image_data: BitArray) -> ResponseBody {
  Bytes(image_data)
}

// Streaming response: chunks are made on demand
pub fn create_stream_body(file_chunks: Yielder(BitArray)) -> ResponseBody {
  Stream(file_chunks)
}

// Stream with a custom content type
pub fn create_csv_download(csv_rows: Yielder(BitArray)) -> Response {
  create_stream_response(ok, csv_rows, "text/csv")
}

// A streaming route gives the controller a request like this one
pub fn create_streaming_request(
  request: Request,
  chunks: Yielder(Result(BitArray, BodyReadError)),
) -> Request {
  // The response module also has a Stream constructor, so name the
  // request one by its module
  Request(..request, body: request.Stream(chunks))
}

pub fn describe_body(body: ResponseBody) -> String {
  case body {
    // Buffered text response
    Text(text) -> "Text: " <> text
    // Buffered binary response
    Bytes(bytes) -> "Bytes: " <> to_string(byte_size(bytes))
    // Streaming response
    File(_) -> "File on disk"
    Upgrade(_) -> "Protocol upgrade"
    Stream(_chunks) -> "Stream"
  }
}
