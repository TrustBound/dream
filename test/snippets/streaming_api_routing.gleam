//// Streaming API reference: streaming routes, middleware and server limits
////
//// A router with streaming routes, middleware that transforms request and
//// response streams, and a server with a larger buffered body limit.

import dream/http/header.{type Header}
import dream/http/request.{
  type BodyReadError, type Request, MalformedBody, Post, Put, Request,
}
import dream/http/response.{
  type Response, Response, Stream, create_text_response,
}
import dream/http/status.{bad_request, ok, unauthorized}
import dream/router.{type Router, route_stream, router}
import dream/servers/mist/server.{server, set_max_body_size}
import gleam/bit_array.{append, byte_size}
import gleam/int.{to_string}
import gleam/list.{any}
import gleam/result
import gleam/yielder.{try_fold}

pub fn create_router() -> Router(context, services) {
  router()
  |> route_stream(
    method: Post,
    path: "/upload",
    controller: upload,
    middleware: [],
  )
  |> route_stream(
    method: Put,
    path: "/files/:id",
    controller: replace_file,
    middleware: [require_api_key],
  )
}

pub fn upload(request: Request, _context, _services) -> Response {
  case request.body {
    request.Stream(chunks) ->
      chunks
      |> try_fold(0, add_chunk_size)
      |> respond_with_total
    _ -> create_text_response(bad_request, "Expected a streaming body")
  }
}

pub fn replace_file(_request: Request, _context, _services) -> Response {
  create_text_response(ok, "File replaced")
}

pub fn require_api_key(
  request: Request,
  context: context,
  services: services,
  next: fn(Request, context, services) -> Response,
) -> Response {
  let has_key = any(request.headers, is_api_key_header)
  case has_key {
    True -> next(request, context, services)
    False -> create_text_response(unauthorized, "Missing API key")
  }
}

pub fn uppercase_incoming(
  request: Request,
  context: context,
  services: services,
  next: fn(Request, context, services) -> Response,
) -> Response {
  case request.body {
    request.Stream(stream) -> {
      let uppercase_stream = yielder.map(stream, uppercase_item)
      let new_request =
        Request(..request, body: request.Stream(uppercase_stream))
      next(new_request, context, services)
    }
    _ -> next(request, context, services)
  }
}

pub fn end_outgoing_chunks_with_newline(
  request: Request,
  context: context,
  services: services,
  next: fn(Request, context, services) -> Response,
) -> Response {
  let response = next(request, context, services)

  case response.body {
    Stream(stream) -> {
      let newline_stream = yielder.map(stream, append_newline)
      Response(..response, body: Stream(newline_stream))
    }
    _ -> response
  }
}

pub fn create_large_payload_server() {
  server()
  // 100MB for large JSON payloads
  |> set_max_body_size(100_000_000)
}

// try_fold stops at an Error item: the connection broke before the end
fn add_chunk_size(
  total: Int,
  item: Result(BitArray, BodyReadError),
) -> Result(Int, BodyReadError) {
  use chunk <- result.map(item)
  total + byte_size(chunk)
}

fn respond_with_total(counted: Result(Int, BodyReadError)) -> Response {
  case counted {
    Ok(total_bytes) ->
      create_text_response(
        ok,
        "Received " <> to_string(total_bytes) <> " bytes",
      )
    Error(MalformedBody) ->
      create_text_response(bad_request, "The upload stopped before its end")
  }
}

fn is_api_key_header(header: Header) -> Bool {
  header.name == "X-Api-Key"
}

// An Error item stays as it is, so the controller still sees the failure
fn uppercase_item(
  item: Result(BitArray, BodyReadError),
) -> Result(BitArray, BodyReadError) {
  result.map(item, uppercase_chunk)
}

fn uppercase_chunk(chunk: BitArray) -> BitArray {
  uppercase_bytes(chunk, <<>>)
}

fn uppercase_bytes(remaining: BitArray, uppercased: BitArray) -> BitArray {
  case remaining {
    <<byte, rest:bytes>> ->
      uppercase_bytes(rest, <<uppercased:bits, uppercase_byte(byte)>>)
    _ -> uppercased
  }
}

// Only the ASCII letters a to z change. Every byte of a multi-byte UTF-8
// character is 128 or more, so a character split across two chunks is kept.
fn uppercase_byte(byte: Int) -> Int {
  case is_lowercase_ascii(byte) {
    True -> byte - 32
    False -> byte
  }
}

fn append_newline(chunk: BitArray) -> BitArray {
  append(chunk, <<"\n":utf8>>)
}

fn is_lowercase_ascii(byte: Int) -> Bool {
  byte >= 97 && byte <= 122
}
