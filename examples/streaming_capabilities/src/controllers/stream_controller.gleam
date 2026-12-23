//// Produce and consume HTTP bodies incrementally.

import dream/context.{type EmptyContext}
import dream/http/request.{type BodyReadError, type Request, Bytes, Stream, Text}
import dream/http/response.{
  type Response, create_stream_response, create_text_response,
}
import dream/http/status.{bad_request, ok}
import dream_http_client/client.{
  type StreamFailure, host, method, new, path, port, scheme,
  stream_failure_to_string, stream_yielder, timeout,
}
import gleam/bit_array.{byte_size, from_string}
import gleam/bytes_tree.{type BytesTree, to_bit_array}
import gleam/function.{identity}
import gleam/http.{Get, Http}
import gleam/int.{to_string}
import gleam/result
import gleam/yielder.{filter_map, map, range, try_fold}
import services.{type Services}

/// Ingress Streaming: Receives a stream and "saves" it (logs size)
///
/// ```gleam
/// import controllers/stream_controller.{upload}
///
/// pub fn handle_request(request, context, services) {
///   upload(request, context, services)
/// }
/// ```
pub fn upload(
  request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  case request.body {
    // Consume the stream "saving" it. try_fold stops at an Error item.
    Stream(stream) ->
      stream
      |> try_fold(0, add_chunk_size)
      |> respond_to_upload
    Text(_) | Bytes(_) ->
      create_text_response(bad_request, "Expected streaming request body")
  }
}

/// Egress Streaming: Generates data on the fly and streams it out
///
/// ```gleam
/// import controllers/stream_controller.{download}
///
/// pub fn handle_request(request, context, services) {
///   download(request, context, services)
/// }
/// ```
pub fn download(
  _request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  // Generate a stream of numbers
  let stream = range(1, 1000) |> map(create_line)

  create_stream_response(ok, stream, "text/plain")
}

/// Bi-Directional Echo: Simply echoes the request stream back
/// Middleware will transform it on the way in AND out
///
/// ```gleam
/// import controllers/stream_controller.{apply_echo}
///
/// pub fn handle_request(request, context, services) {
///   apply_echo(request, context, services)
/// }
/// ```
pub fn apply_echo(
  request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  case request.body {
    // Echo the stream back. The middleware does the heavy lifting
    // (uppercase -> replace space). The response is already on its way when
    // a read fails, so the echo keeps each Ok chunk and ends at an Error.
    Stream(stream) ->
      create_stream_response(ok, filter_map(stream, identity), "text/plain")
    Text(_) | Bytes(_) ->
      create_text_response(bad_request, "Expected streaming request body")
  }
}

/// Proxy Streaming: Streams from mock server
/// Demonstrates using dream_http_client to proxy a stream
///
/// ```gleam
/// import controllers/stream_controller.{proxy}
///
/// pub fn handle_request(request, context, services) {
///   proxy(request, context, services)
/// }
/// ```
pub fn proxy(
  _request: Request,
  _context: EmptyContext,
  _services: Services,
) -> Response {
  // Use dream_http_client to stream from mock server
  let request =
    new()
    |> method(Get)
    |> scheme(Http)
    |> host("localhost")
    |> port(9876)
    |> path("/stream/fast")
    |> timeout(15_000)

  // Stream from mock server. A failure ends the stream with an error line,
  // because the 200 status is already sent when the failure occurs.
  let stream = stream_yielder(request) |> map(format_chunk_or_failure_line)

  create_stream_response(ok, stream, "text/plain")
}

fn add_chunk_size(
  accumulator: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, BodyReadError) {
  use chunk <- result.map(item)
  // Simulate saving to disk
  accumulator + byte_size(chunk)
}

fn respond_to_upload(counted: Result(Int, BodyReadError)) -> Response {
  case counted {
    Ok(total_bytes) ->
      create_text_response(
        ok,
        "Uploaded " <> to_string(total_bytes) <> " bytes successfully",
      )
    // The connection broke before the client sent the whole body
    Error(_read_error) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}

fn create_line(n: Int) -> BitArray {
  let line = "Line " <> to_string(n) <> "\n"
  from_string(line)
}

fn format_chunk_or_failure_line(
  result: Result(BytesTree, StreamFailure),
) -> BitArray {
  case result {
    Ok(chunk) -> to_bit_array(chunk)
    Error(failure) ->
      from_string(
        "Proxy stream failed: " <> stream_failure_to_string(failure) <> "\n",
      )
  }
}
