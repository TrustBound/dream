//// stream_controller.gleam
////
//// Controller for streaming example routes.
//// Follows Rails controller naming conventions.

import dream/context.{type EmptyContext}
import dream/http/request.{type Request}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{internal_server_error, ok}
import dream/router.{type EmptyServices}
import dream_http_client/client.{
  type HttpResponse, type StreamFailure, RequestError, ResponseError, add_header,
  body_text, host, method, path, port, scheme, send, stream_failure_to_string,
  stream_yielder, timeout, transport_error_to_string,
}
import gleam/bit_array.{to_string}
import gleam/bytes_tree.{type BytesTree, to_bit_array}
import gleam/http.{Get, Http}
import gleam/list.{try_map}
import gleam/result
import gleam/string.{join}
import gleam/yielder.{to_list}
import views/stream_view.{
  format_error, format_fetch, format_index, format_stream,
}

/// Index action - displays available routes
///
/// ```gleam
/// import controllers/stream_controller.{index}
///
/// pub fn handle_request(request, context, services) {
///   index(request, context, services)
/// }
/// ```
pub fn index(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_text_response(ok, format_index())
}

/// Show action - demonstrates streaming HTTP requests
///
/// ```gleam
/// import controllers/stream_controller.{show}
///
/// pub fn handle_request(request, context, services) {
///   show(request, context, services)
/// }
/// ```
pub fn show(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  // Make a streaming request to mock server
  let request =
    client.new()
    |> method(Get)
    |> scheme(Http)
    |> host("localhost")
    |> port(9876)
    |> path("/stream/fast")
    |> add_header("User-Agent", "Dream-Streaming-Example")
    |> timeout(15_000)

  // Stream the response chunks
  let chunks = stream_yielder(request) |> to_list

  // Convert chunks to strings and concatenate
  let body_result = chunks |> try_map(chunk_to_result)

  case body_result {
    Ok(strings) -> {
      let body_string = join(strings, "")
      create_text_response(ok, format_stream(body_string))
    }
    Error(error) ->
      create_text_response(internal_server_error, format_error(error))
  }
}

/// New action - demonstrates non-streaming HTTP requests
///
/// ```gleam
/// import controllers/stream_controller.{new}
///
/// pub fn handle_request(request, context, services) {
///   new(request, context, services)
/// }
/// ```
pub fn new(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  // Make a non-streaming request to mock server
  let request =
    client.new()
    |> method(Get)
    |> scheme(Http)
    |> host("localhost")
    |> port(9876)
    |> path("/json")
    |> add_header("User-Agent", "Dream-Fetch-Example")
    |> timeout(5000)

  create_stream_response(request)
}

fn chunk_to_result(
  result: Result(BytesTree, StreamFailure),
) -> Result(String, String) {
  case result {
    Ok(chunk) -> Ok(chunk_to_string(chunk))
    Error(failure) -> Error(stream_failure_to_string(failure))
  }
}

fn chunk_to_string(chunk: BytesTree) -> String {
  to_bit_array(chunk)
  |> to_string
  |> result.unwrap("")
}

/// Returns the body of an upstream response as text.
fn get_text(response: HttpResponse) -> String {
  case body_text(response) {
    Ok(text) -> text
    Error(Nil) -> "The body is not text"
  }
}

fn create_stream_response(request) {
  case send(request) {
    Ok(response) -> create_text_response(ok, format_fetch(get_text(response)))
    Error(ResponseError(response: response)) ->
      create_text_response(
        internal_server_error,
        format_error(get_text(response)),
      )
    Error(RequestError(error: transport_error)) ->
      create_text_response(
        internal_server_error,
        format_error(transport_error_to_string(transport_error)),
      )
  }
}
