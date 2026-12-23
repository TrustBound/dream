//// Request conversion from Mist to Dream format
////
//// The reference [Dream vs Mist](https://github.com/TrustBound/dream/blob/3.0.0/docs/reference/dream-vs-mist.md) shows what this conversion does for you.
////
//// This module provides functions to convert Mist HTTP requests
//// to Dream request format, including method, header, and cookie conversion.
////
//// This is an internal module used by the Dream server implementation.
//// Most applications won't need to use this directly.

import dream/dream.{parse_cookies_from_headers}
import dream/http/header.{type Header, Header}
import dream/http/request.{
  type Method, type Request, Connect, Delete, Get, Head, Http, Http1, Https,
  Options, Other, Patch, Post, Put, Request, Text, Trace,
}
import gleam/erlang/process.{self}
import gleam/http.{
  type Method as HttpMethod, Connect as HttpConnect, Delete as HttpDelete,
  Get as HttpGet, Head as HttpHead, Http as HttpScheme, Https as HttpHttps,
  Options as HttpOptions, Other as HttpOther, Patch as HttpPatch,
  Post as HttpPost, Put as HttpPut, Trace as HttpTrace,
}
import gleam/http/request as http_request
import gleam/int.{parse}
import gleam/list.{key_find, map}
import gleam/option.{None, Some, from_result, unwrap}
import gleam/result.{try}
import gleam/string.{inspect}
import mist.{
  type Connection, type IpAddress, get_connection_info, ip_address_to_string,
}

/// Generate a simple request ID
///
/// Creates a request ID using the current process ID.
/// This provides a unique identifier for each request that can be used
/// for logging, tracing, and debugging.
///
/// In production applications, you may want to use UUID or a more
/// sophisticated ID generation strategy.
///
/// ## Example
///
/// ### Generate a request ID <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_request_id.gleam#L5-L9"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn new_request_id() -> String {
///   let request_id = generate_request_id()
///   // Returns something like: "//erl(<0.123.0>)"
///   request_id
/// }
/// ```
pub fn generate_request_id() -> String {
  // Simple ID generation - in production you might want to use UUID
  let process_id = self()
  let process_id_string = inspect(process_id)
  process_id_string
}

/// Convert Mist request metadata to Dream request format
///
/// Converts a Mist HTTP request (headers, method, path, etc.) to Dream's
/// unified request format, but leaves the body empty. The body handling
/// is deferred until after route matching to support streaming.
///
/// ## Parameters
///
/// - `mist_request`: The original Mist request with Connection
///
/// ## Returns
///
/// A tuple of `#(Dream Request, request_id)` where:
/// - Dream Request contains all HTTP metadata (empty body: `Text("")`)
/// - request_id is a unique identifier for this request
///
/// ## Example
///
/// ### Read the request metadata <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_convert_metadata.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `request.convert_metadata` in
/// //// `dream/servers/mist/request`.
///
/// import dream/http/request.{method_to_string}
/// import dream/servers/mist/request.{request_to_metadata} as _
/// import gleam/bytes_tree.{from_string}
/// import gleam/http/request.{type Request} as _
/// import gleam/http/response.{type Response, new, set_body}
/// import mist.{type Connection, type ResponseData, Bytes}
///
/// pub fn describe(request: Request(Connection)) -> Response(ResponseData) {
///   // The Dream request has the method, path, query and headers, with an
///   // empty body
///   let #(dream_request, _request_id) = request_to_metadata(request)
///   // GET /users?page=2 gives "GET /users?page=2"
///   let description =
///     method_to_string(dream_request.method)
///     <> " "
///     <> dream_request.path
///     <> "?"
///     <> dream_request.query
///   new(200)
///   |> set_body(Bytes(from_string(description)))
/// }
/// ```
pub fn request_to_metadata(
  mist_request: http_request.Request(Connection),
) -> #(Request, String) {
  // Generate request_id for context creation
  let request_id = generate_request_id()

  // Convert HTTP method
  let method = convert_method(mist_request.method)

  // Convert protocol
  let protocol = get_protocol(mist_request)

  // Convert HTTP version (defaulting to HTTP/1.1 for now)
  let version = Http1

  // Get path and query
  let path = mist_request.path
  let query = unwrap(mist_request.query, "")

  // Convert headers
  let headers = map(mist_request.headers, convert_header)

  // Parse cookies from headers
  let cookies = parse_cookies_from_headers(headers)

  // Get content type
  let content_type =
    key_find(mist_request.headers, "content-type")
    |> from_result

  // Get content length
  let content_length =
    key_find(mist_request.headers, "content-length")
    |> try(parse)
    |> from_result

  // Get client info
  let connection_info = get_connection_info(mist_request.body)
  let remote_address = case connection_info {
    Ok(connection_info) -> {
      let ip_address: IpAddress = connection_info.ip_address
      // Dotted decimal for IPv4, and the RFC 5952 form for IPv6. An IPv4
      // client of an IPv6 socket arrives here as IPv4.
      Some(ip_address_to_string(ip_address))
    }
    Error(_) -> None
  }

  let request =
    Request(
      method: method,
      protocol: protocol,
      version: version,
      path: path,
      query: query,
      params: [],
      host: option.Some(mist_request.host),
      port: mist_request.port,
      remote_address: remote_address,
      body: Text(""),
      headers: headers,
      cookies: cookies,
      content_type: content_type,
      content_length: content_length,
    )

  #(request, request_id)
}

/// Convert HTTP method from gleam/http format to Dream format
///
/// Each method keeps its meaning. A method with no own constructor becomes
/// `Other` with its name exactly as the client sent it. The server gives a
/// standard name only in upper case: a lower-case `get` arrives as
/// `HttpOther("get")` and stays `Other("get")`, because RFC 9110 section 9.1
/// makes method names case-sensitive.
fn convert_method(http_method: HttpMethod) -> Method {
  case http_method {
    HttpGet -> Get
    HttpPost -> Post
    HttpPut -> Put
    HttpDelete -> Delete
    HttpPatch -> Patch
    HttpOptions -> Options
    HttpHead -> Head
    HttpConnect -> Connect
    HttpTrace -> Trace
    HttpOther(name) -> Other(name)
  }
}

fn convert_header(header: #(String, String)) -> Header {
  Header(name: header.0, value: header.1)
}

fn get_protocol(mist_request: http_request.Request(Connection)) {
  case mist_request.scheme {
    HttpScheme -> Http
    HttpHttps -> Https
  }
}
