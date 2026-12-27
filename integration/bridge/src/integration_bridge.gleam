//// Lets Dream's Elixir integration tests send requests with
//// dream_http_client.
////
//// The Cucumber step definitions call `request/6` from Elixir as
//// `:integration_bridge.request(...)`. The same scenarios then run over
//// HTTP/1.1 and over HTTP/2, through Dream's own client.

import dream_http_client/client.{
  type ClientRequest, type HttpResponse, type Protocols, Http1Only, Http2Only,
  ResponseError, add_header, auto_redirect, host, new, on_stream_chunk,
  on_stream_end, on_stream_error, on_stream_start, start_stream,
}
import gleam/erlang/atom.{create}
import gleam/erlang/process.{type Pid}
import gleam/http.{type Scheme, Http, Https, parse_method}
import gleam/list.{fold, map}
import gleam/option.{type Option, None, Some, unwrap}
import gleam/result.{replace, replace_error, try}
import gleam/string.{inspect}
import gleam/uri.{parse}

/// Sends one request and waits for the whole response.
///
/// - `method`: an HTTP method, such as `"GET"`
/// - `url`: the full URL, such as `"https://localhost:3000/users/1"`
/// - `protocol`: `"http1"` or `"http2"`. With `"http2"` the client speaks only
///   HTTP/2, so a response proves the server answered over HTTP/2.
/// - `certificate_authority_file`: the PEM file to trust over HTTPS, or `""`
///   for the system certificate authorities
///
/// Returns `Ok(#(status, headers, body))`, or `Error(reason)` as text.
///
/// ```gleam
/// import integration_bridge.{request}
///
/// pub fn preview(headers) {
///   request(
///     "GET",
///     "http://localhost:3000/health",
///     headers,
///     "Hello",
///     "http1",
///     "priv/test_ca.pem",
///   )
/// }
/// ```
pub fn request(
  method: String,
  url: String,
  headers: List(#(String, String)),
  body: String,
  protocol: String,
  certificate_authority_file: String,
) -> Result(#(Int, List(#(String, String)), BitArray), String) {
  use method <- try(
    parse_method(method)
    |> replace_error("Unknown HTTP method: " <> method),
  )
  use parsed <- try(
    parse(url)
    |> replace_error("Invalid URL: " <> url),
  )
  use scheme <- try(parse_scheme(parsed.scheme))
  use protocols <- try(parse_protocol(protocol))

  let request =
    new()
    |> client.method(method)
    |> client.scheme(scheme)
    |> host(unwrap(parsed.host, "localhost"))
    |> client.path(parsed.path)
    |> client.body(body)
    |> client.protocols(protocols)
    |> auto_redirect(False)
    |> add_port(parsed.port)
    |> add_query(parsed.query)
    |> add_certificate_authority_file(certificate_authority_file)
    |> add_headers(headers)

  // The client returns responses with a status of 400 or more as
  // `ResponseError`. The scenarios check those statuses, so they count as
  // answers here.
  get_client_response(request)
}

/// Starts a streaming request and sends what arrives to `receiver` as
/// messages, each tagged with `reference`:
///
/// - `{dream_stream_status, Reference, Status}` when the response starts
/// - `{dream_stream_headers, Reference, Headers}` right after it
/// - `{dream_stream_chunk, Reference, Data}` for each part of the body
/// - `{dream_stream_end, Reference}` at the end
/// - `{dream_stream_error, Reference, Reason}` on failure
///
/// The arguments are the same as for `request/6`, without a body.
///
/// ```gleam
/// import integration_bridge.{stream}
///
/// pub fn preview(headers, receiver, reference) {
///   stream(
///     "GET",
///     "http://localhost:3000/health",
///     headers,
///     "http1",
///     "priv/test_ca.pem",
///     receiver,
///     reference,
///   )
/// }
/// ```
pub fn stream(
  method: String,
  url: String,
  headers: List(#(String, String)),
  protocol: String,
  certificate_authority_file: String,
  receiver: Pid,
  reference: reference,
) -> Result(Nil, String) {
  use method <- try(
    parse_method(method)
    |> replace_error("Unknown HTTP method: " <> method),
  )
  use parsed <- try(
    parse(url)
    |> replace_error("Invalid URL: " <> url),
  )
  use scheme <- try(parse_scheme(parsed.scheme))
  use protocols <- try(parse_protocol(protocol))

  new()
  |> client.method(method)
  |> client.scheme(scheme)
  |> host(unwrap(parsed.host, "localhost"))
  |> client.path(parsed.path)
  |> client.protocols(protocols)
  |> add_port(parsed.port)
  |> add_query(parsed.query)
  |> add_certificate_authority_file(certificate_authority_file)
  |> add_headers(headers)
  |> on_stream_start(fn(response_headers) {
    send(receiver, #(create("dream_stream_status"), reference, 200))
    send(receiver, #(
      create("dream_stream_headers"),
      reference,
      map(response_headers, fn(header) { #(header.name, header.value) }),
    ))
    Nil
  })
  |> on_stream_chunk(fn(data) {
    send(receiver, #(create("dream_stream_chunk"), reference, data))
    Nil
  })
  |> on_stream_end(fn(_trailers) {
    send(receiver, #(create("dream_stream_end"), reference))
    Nil
  })
  |> on_stream_error(fn(failure) {
    send(receiver, #(create("dream_stream_error"), reference, inspect(failure)))
    Nil
  })
  |> start_stream()
  |> replace(Nil)
}

@external(erlang, "erlang", "send")
fn send(receiver: Pid, message: message) -> message

fn response_to_tuple(
  response: HttpResponse,
) -> #(Int, List(#(String, String)), BitArray) {
  #(
    response.status,
    map(response.headers, fn(header) { #(header.name, header.value) }),
    response.body,
  )
}

fn parse_scheme(scheme: Option(String)) -> Result(Scheme, String) {
  case scheme {
    Some("https") -> Ok(Https)
    Some("http") -> Ok(Http)
    Some(other) -> Error("Unsupported scheme: " <> other)
    None -> Error("The URL has no scheme")
  }
}

fn parse_protocol(protocol: String) -> Result(Protocols, String) {
  case protocol {
    "http1" -> Ok(Http1Only)
    "http2" -> Ok(Http2Only)
    other -> Error("Unknown protocol: " <> other <> " (use http1 or http2)")
  }
}

fn add_port(request: ClientRequest, port: Option(Int)) -> ClientRequest {
  case port {
    Some(port) -> client.port(request, port)
    None -> request
  }
}

fn add_query(request: ClientRequest, query: Option(String)) -> ClientRequest {
  case query {
    Some(query) -> client.query(request, query)
    None -> request
  }
}

fn add_certificate_authority_file(
  request: ClientRequest,
  path: String,
) -> ClientRequest {
  case path {
    "" -> request
    path -> client.certificate_authority_file(request, path)
  }
}

fn add_headers(
  request: ClientRequest,
  headers: List(#(String, String)),
) -> ClientRequest {
  fold(headers, request, fn(request, header) {
    add_header(request, header.0, header.1)
  })
}

fn get_client_response(request) {
  case client.send(request) {
    Ok(response) -> Ok(response_to_tuple(response))
    Error(ResponseError(response)) -> Ok(response_to_tuple(response))
    Error(error) -> Error(inspect(error))
  }
}
