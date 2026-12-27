//// Streaming guide: Ingress Streaming
////
//// Streaming routes and a controller that reads a streamed request body,
//// as shown in docs/guides/streaming.md.

import dream/http/request.{
  type BodyReadError, type Request, Bytes, MalformedBody, Post, Put, Stream,
  Text,
}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{bad_request, ok}
import dream/router.{type Router, route, route_stream, router}
import gleam/bit_array.{byte_size, from_string}
import gleam/int.{to_string}
import gleam/result.{map}
import gleam/yielder.{type Yielder, try_fold}

pub fn create_router() -> Router(context, services) {
  router()
  // Regular route: the body is buffered as a String
  |> route(
    method: Post,
    path: "/upload",
    controller: upload_buffered,
    middleware: [],
  )
  // Streaming route: the body is a Yielder of Result(BitArray, BodyReadError)
  |> route_stream(
    method: Post,
    path: "/upload_stream",
    controller: upload_stream,
    middleware: [],
  )
}

pub fn upload_buffered(request: Request, _context, _services) -> Response {
  case request.body {
    Text(text) -> create_upload_response(Ok(byte_size(from_string(text))))
    Bytes(bytes) -> create_upload_response(Ok(byte_size(bytes)))
    Stream(_chunks) ->
      create_text_response(bad_request, "Expected buffered request body")
  }
}

pub fn upload_stream(request: Request, _context, _services) -> Response {
  case request.body {
    Stream(stream) ->
      count_stream_bytes(stream)
      |> create_upload_response
    _ -> create_text_response(bad_request, "Expected streaming request body")
  }
}

// DON'T: assume every POST route streams. This body arrives buffered.
pub fn create_buffered_upload_router() -> Router(context, services) {
  router()
  |> route(
    method: Post,
    path: "/upload",
    controller: upload_stream,
    middleware: [],
  )
}

// DO: mark streaming routes explicitly. This body is a Yielder of Results.
pub fn create_streaming_upload_router() -> Router(context, services) {
  router()
  |> route_stream(
    method: Post,
    path: "/upload",
    controller: upload_stream,
    middleware: [],
  )
}

// stream_route works with any HTTP method
pub fn create_file_router() -> Router(context, services) {
  router()
  |> route_stream(
    method: Put,
    path: "/files/:name",
    controller: upload_stream,
    middleware: [],
  )
}

// try_fold stops at the first Error item
fn count_stream_bytes(
  stream: Yielder(Result(BitArray, BodyReadError)),
) -> Result(Int, BodyReadError) {
  try_fold(stream, 0, add_chunk_size)
}

fn add_chunk_size(
  total: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, BodyReadError) {
  use chunk <- map(item)
  total + byte_size(chunk)
}

fn create_upload_response(counted: Result(Int, BodyReadError)) -> Response {
  case counted {
    Ok(total_bytes) ->
      create_text_response(
        ok,
        "Uploaded " <> to_string(total_bytes) <> " bytes successfully",
      )
    // The connection broke before the client sent the whole body
    Error(MalformedBody) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}
