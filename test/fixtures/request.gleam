//// Reusable request fixtures for tests.
////
//// Provides factory functions for creating test requests with sensible defaults.

import dream/http/request.{
  type Method, type Request, Bytes, Http, Http1, Request, Stream, Text,
}
import gleam/bit_array.{from_string}
import gleam/list
import gleam/option.{None}
import gleam/yielder.{type Yielder, from_list}

/// Create a minimal test request with sensible defaults.
pub fn create_request(method: Method, path: String) -> Request {
  Request(
    method: method,
    protocol: Http,
    version: Http1,
    path: path,
    query: "",
    params: [],
    host: None,
    port: None,
    remote_address: None,
    body: Text(""),
    headers: [],
    cookies: [],
    content_type: None,
    content_length: None,
  )
}

/// Create request with a body.
pub fn create_request_with_body(
  method: Method,
  path: String,
  body: String,
) -> Request {
  Request(..create_request(method, path), body: Text(body))
}

/// Create request with a binary body.
pub fn create_request_with_bytes(
  method: Method,
  path: String,
  bytes: BitArray,
) -> Request {
  Request(..create_request(method, path), body: Bytes(bytes))
}

/// Create request with query string.
pub fn create_request_with_query(
  method: Method,
  path: String,
  query: String,
) -> Request {
  Request(..create_request(method, path), query: query)
}

/// Create request with URL parameters.
pub fn create_request_with_params(
  method: Method,
  path: String,
  params: List(#(String, String)),
) -> Request {
  Request(..create_request(method, path), params: params)
}

/// Create request with a streaming body.
pub fn create_streaming_request(
  method: Method,
  path: String,
  stream: Yielder(BitArray),
) -> Request {
  Request(..create_request(method, path), body: Stream(yielder.map(stream, Ok)))
}

/// Create request with a streaming body from string chunks.
pub fn create_streaming_request_from_strings(
  method: Method,
  path: String,
  chunks: List(String),
) -> Request {
  let stream =
    chunks
    |> list.map(from_string)
    |> list.map(Ok)
    |> from_list
  Request(..create_request(method, path), body: Stream(stream))
}
