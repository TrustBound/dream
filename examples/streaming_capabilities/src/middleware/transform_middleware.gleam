//// Transform streamed responses without first buffering the entire body.

import dream/context.{type EmptyContext}
import dream/http/request.{
  type BodyReadError, type Request, Bytes, Request, Stream, Text,
}
import dream/http/response.{type Response, Response, Stream as ResponseStream}
import gleam/bit_array.{from_string, to_string}
import gleam/result
import gleam/string.{replace, uppercase}
import gleam/yielder
import services.{type Services}

/// Middleware that converts all incoming stream chunks to uppercase
///
/// ```gleam
/// import middleware/transform_middleware.{apply_uppercase_incoming}
///
/// pub fn process_request(request, context, services, next) {
///   apply_uppercase_incoming(request, context, services, next)
/// }
/// ```
pub fn apply_uppercase_incoming(
  request: Request,
  context: EmptyContext,
  services: Services,
  next: fn(Request, EmptyContext, Services) -> Response,
) -> Response {
  case request.body {
    Stream(stream) -> {
      let transformed_stream =
        stream
        |> yielder.map(format_uppercase_item)

      let new_request = Request(..request, body: Stream(transformed_stream))
      next(new_request, context, services)
    }
    // If not a stream, pass through unchanged
    Text(_) | Bytes(_) -> next(request, context, services)
  }
}

/// Middleware that replaces spaces with underscores in outgoing stream chunks
///
/// ```gleam
/// import middleware/transform_middleware.{apply_space_replacement}
///
/// pub fn process_request(request, context, services, next) {
///   apply_space_replacement(request, context, services, next)
/// }
/// ```
pub fn apply_space_replacement(
  request: Request,
  context: EmptyContext,
  services: Services,
  next: fn(Request, EmptyContext, Services) -> Response,
) -> Response {
  let response = next(request, context, services)

  case response.body {
    ResponseStream(stream) -> {
      let transformed_stream =
        stream
        |> yielder.map(format_space_chunk)

      Response(..response, body: ResponseStream(transformed_stream))
    }
    // If not a stream, pass through unchanged
    _ -> response
  }
}

// An Error item stays as it is, so the controller still sees the failure
fn format_uppercase_item(
  item: Result(BitArray, BodyReadError),
) -> Result(BitArray, BodyReadError) {
  result.map(item, format_uppercase_chunk)
}

fn format_uppercase_chunk(chunk: BitArray) -> BitArray {
  case to_string(chunk) {
    Ok(text) -> {
      text
      |> uppercase
      |> from_string
    }
    // If invalid UTF-8, pass through (or handle error)
    Error(Nil) -> chunk
  }
}

fn format_space_chunk(chunk: BitArray) -> BitArray {
  case to_string(chunk) {
    Ok(text) -> {
      text
      |> replace(" ", "_")
      |> from_string
    }
    // If invalid UTF-8, pass through
    Error(Nil) -> chunk
  }
}
