//// HTTP request types and utilities
////
//// Guides: [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html) and [Stream responses and uploads](https://hexdocs.pm/dream/3.0.0/guides/streaming.html).
////
//// Core request types and functions for working with HTTP requests in Dream.
//// Includes request methods, path parameters, query parameters, and request inspection.
////
//// ## Quick Example
////
//// ### Show a user <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request_module.gleam#L2-L23"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// import dream/http/request.{type Request, get_int_param}
//// import dream/http/response.{create_json_response, create_text_response}
//// import dream/http/status.{bad_request, ok}
//// import gleam/json.{object, string, to_string}
//// import gleam/result
////
//// pub type Services {
////   Services(find_user: fn(Int) -> Result(String, String))
//// }
////
//// pub fn show_user(request: Request, _context, services: Services) {
////   let result = {
////     use id <- result.try(get_int_param(request, "id"))
////     services.find_user(id) |> result.map_error(BadRequest)
////   }
////
////   case result {
////     Ok(user) -> create_json_response(ok, user_to_json(user))
////     Error(reason) ->
////       create_text_response(bad_request, get_error_message(reason))
////   }
//// }
//// ```

import dream/http/cookie.{type Cookie}
import dream/http/error.{type Error, BadRequest}
import dream/http/header.{type Header}
import dream/internal/routing/path_parameter.{find}
import gleam/bit_array.{append, to_string}
import gleam/float
import gleam/http
import gleam/int
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string.{contains, lowercase, replace, split, split_once}
import gleam/uri.{percent_decode}
import gleam/yielder.{type Yielder, try_fold}

/// HTTP request methods
///
/// The method of a request, and the method that a route responds to. The
/// nine methods that RFC 9110 and RFC 5789 define each have a constructor.
/// Every other method is `Other`, with its name exactly as the client sent
/// it. Method names are case-sensitive (RFC 9110, section 9.1), so
/// `Other("PURGE")` and `Other("purge")` are two different methods. The
/// server never changes one method into another: a request with a method
/// that has no route gets 404.
///
/// ## Example
///
/// ### Route by method <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request_methods.gleam#L2-L26"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/request.{Delete, Get, Post, Put}
/// import dream/router.{route, router}
///
/// pub fn user_router() {
///   router()
///   |> route(method: Get, path: "/users", controller: list_users, middleware: [])
///   |> route(
///     method: Post,
///     path: "/users",
///     controller: create_user,
///     middleware: [],
///   )
///   |> route(
///     method: Put,
///     path: "/users/:id",
///     controller: update_user,
///     middleware: [],
///   )
///   |> route(
///     method: Delete,
///     path: "/users/:id",
///     controller: delete_user,
///     middleware: [],
///   )
/// }
/// ```
pub type Method {
  /// Submit data for the target resource to process.
  Post
  /// Retrieve a representation of the resource.
  Get
  /// Create or replace the resource at the requested address.
  Put
  /// Request removal of the target resource.
  Delete
  /// Apply a partial change to the target resource.
  Patch
  /// Ask which operations the resource supports.
  Options
  /// Retrieve the response headers without a response body.
  Head
  /// Establish a tunnel to the requested destination.
  Connect
  /// Request a diagnostic loopback of the incoming message.
  Trace
  /// Preserve the exact spelling of an unrecognized method.
  Other(String)
}

/// HTTP protocol type
///
/// Specifies whether the request came over HTTP or HTTPS.
///
/// ## Example
///
/// ### Check the protocol <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request.gleam#L17-L22"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn describe_protocol(request: Request) -> String {
///   case request.protocol {
///     Http -> "Insecure connection"
///     Https -> "Secure connection"
///   }
/// }
/// ```
pub type Protocol {
  /// Use the unencrypted HTTP scheme.
  Http
  /// Use HTTP over TLS.
  Https
}

/// HTTP version type
///
/// Specifies which HTTP protocol version was used.
/// Most requests will be Http1 (HTTP/1.1).
///
/// ## Example
///
/// ### Check the HTTP version <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request.gleam#L24-L30"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn describe_version(request: Request) -> String {
///   case request.version {
///     Http1 -> "HTTP/1.1"
///     Http2 -> "HTTP/2"
///     Http3 -> "HTTP/3 (QUIC)"
///   }
/// }
/// ```
pub type Version {
  /// Exchange HTTP/1 messages on the connection.
  Http1
  /// Exchange multiplexed HTTP/2 streams.
  Http2
  /// Identify requests using HTTP/3 over QUIC.
  Http3
}

/// HTTP request type
///
/// Represents a complete HTTP request with all its data.
/// This is what your controllers receive as their first parameter.
///
/// ## Fields
///
/// - `method`: HTTP method (Get, Post, Put, etc.)
/// - `protocol`: HTTP or HTTPS
/// - `version`: HTTP version (Http1, Http2, Http3)
/// - `path`: Request path (e.g., "/users/123")
/// - `query`: Raw query string (e.g., "format=json&page=2")
/// - `params`: Path parameters extracted by router (e.g., [#("id", "123")])
/// - `host`: Host header value (e.g., "example.com")
/// - `port`: Port number (e.g., 443)
/// - `remote_address`: Client IP address as text: dotted decimal for IPv4,
///   and the RFC 5952 form for IPv6 (for example `2601:282:a00:b38::421d`)
/// - `body`: Request body as a `RequestBody`: `Text` or `Bytes` on a normal
///   route, `Stream` on a route added with `route_stream`
/// - `headers`: List of HTTP headers
/// - `cookies`: List of cookies
/// - `content_type`: Content-Type header value
/// - `content_length`: Content-Length header value
///
/// ## Example
///
/// ### Read request data <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request.gleam#L32-L39"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn show_user(request: Request, _context, _services) -> Response {
///   // Access request data
///   let method = method_to_string(request.method)
///   let path = request.path
///
///   // Read the body as text and the path parameter as an Int
///   create_user_response(request, method, path)
/// }
/// ```
pub type Request {
  /// The incoming method, target, headers, body and routing information.
  Request(
    method: Method,
    protocol: Protocol,
    version: Version,
    path: String,
    query: String,
    // Raw query string
    params: List(#(String, String)),
    // Path parameters extracted from route pattern
    host: Option(String),
    port: Option(Int),
    remote_address: Option(String),
    body: RequestBody,
    headers: List(Header),
    cookies: List(Cookie),
    content_type: Option(String),
    content_length: Option(Int),
  )
}

/// Request body
///
/// The body of a request, in the shape that the route gives it. A normal
/// route reads the whole body before the controller runs. A body that is
/// valid UTF-8 arrives as `Text`, and an empty body is `Text("")`. Any other
/// body arrives as `Bytes` with the exact bytes the client sent, so a binary
/// upload is never lost. A route added with `route_stream` does not read the
/// body first: the body arrives as `Stream`, and the controller reads the
/// chunks when it needs them. Each item of the stream is `Ok(chunk)`, or
/// `Error(BodyReadError)` when a read from the connection fails, for example
/// because the client sent 5 of 10 bytes and the connection broke. After an
/// `Error` item the stream ends. The controller owns the answer to that
/// failure, and because each item is a `Result`, code that uses an item as
/// bytes does not compile until it handles the `Error`.
///
/// The constructor names are the same as the names of `ResponseBody` in
/// `dream/http/response`, so a request and a response read the same way. In
/// a module that uses both, qualify one of them, for example `request.Text`.
///
/// ## Example
///
/// ### Measure the body <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request_body.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc comment of `request.RequestBody`.
///
/// import dream/http/request.{type BodyReadError, type Request, Bytes, Stream, Text}
/// import gleam/bit_array.{byte_size, from_string}
/// import gleam/result.{map}
/// import gleam/yielder.{try_fold}
///
/// pub fn body_size(request: Request) -> Result(Int, BodyReadError) {
///   case request.body {
///     // A normal route, body is valid UTF-8
///     Text(text) -> Ok(byte_size(from_string(text)))
///     // A normal route, body is not valid UTF-8
///     Bytes(bytes) -> Ok(byte_size(bytes))
///     // A stream_route: add up the chunks as they arrive. An Error item means
///     // that the connection broke before the end, and try_fold stops there.
///     Stream(chunks) -> try_fold(chunks, 0, add_chunk_size)
///   }
/// }
///
/// fn add_chunk_size(
///   total: Int,
///   item: Result(BitArray, BodyReadError),
/// ) -> Result(Int, BodyReadError) {
///   use chunk <- map(item)
///   total + byte_size(chunk)
/// }
/// ```
pub type RequestBody {
  /// The body is already decoded as UTF-8 text.
  Text(String)
  /// Keep binary data intact without attempting to decode it.
  Bytes(BitArray)
  /// Consume the body one chunk at a time.
  Stream(Yielder(Result(BitArray, BodyReadError)))
}

/// Why a read of a streamed request body failed
///
/// The server reports one cause. `MalformedBody` means that the server could
/// not read the rest of the body: the connection closed before the end of
/// the body, no data came in the read timeout, or the chunked framing was
/// not valid. The server does not tell these cases apart.
pub type BodyReadError {
  /// Invalid chunk framing or a stream that ended before the last chunk.
  MalformedBody
}

/// Why a request cannot be converted to UTF-8 text.
pub type BodyTextError {
  /// A buffered or streamed sequence contains invalid UTF-8.
  InvalidUtf8
  /// Reading the input failed before all bytes were available.
  ReadFailed(reason: BodyReadError)
}

/// Path parameter with automatic type conversion and format detection
///
/// When you extract a path parameter with `get_param()`, you get a PathParam that:
/// - Detects format extensions (e.g., "123.json" → value="123", format=Some("json"))
/// - Provides automatic conversions to Int and Float
/// - Keeps the raw value for custom parsing
///
/// This makes content negotiation and type conversion trivial.
pub type PathParam {
  /// A captured route value with its raw spelling and parsed representation.
  PathParam(
    raw: String,
    value: String,
    format: Option(String),
    as_int: Result(Int, Nil),
    as_float: Result(Float, Nil),
  )
}

/// Get the request body as a string
///
/// Gives the body as text for every body shape, so a controller that wants
/// text does not need to match on `RequestBody`. `Text` gives its string.
/// `Bytes` gives `Ok` only when the bytes are valid UTF-8. `Stream` reads
/// every chunk, joins them, and then converts the result, so the stream is
/// used up after this call. A body that is not valid UTF-8 gives
/// `Error(InvalidUtf8)`. A failed stream gives `Error(ReadFailed(reason))`.
///
/// ## Example
///
/// ### Read the body <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request.gleam#L41-L49"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn show_body(request: Request, _context, _services) -> Response {
///   case get_body_as_string(request) {
///     Ok(body) -> create_text_response(ok, body)
///     Error(ReadFailed(_)) ->
///       create_text_response(bad_request, "Body read failed")
///     Error(InvalidUtf8) ->
///       create_text_response(bad_request, "Body is not valid UTF-8")
///   }
/// }
/// ```
///
/// Guide: [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html).
pub fn get_body_as_string(request: Request) -> Result(String, BodyTextError) {
  case request.body {
    Text(text) -> Ok(text)
    Bytes(bytes) -> bytes_to_text(bytes)
    Stream(chunks) ->
      chunks
      |> try_fold(<<>>, add_chunk)
      |> result.map_error(ReadFailed)
      |> result.try(bytes_to_text)
  }
}

// Method conversion utilities

/// Convert Method to its string representation
///
/// A standard method gives its upper-case name. `Other` gives its name
/// exactly as it is, so `Other("purge")` gives `"purge"`.
///
/// ## Example
///
/// ### Get the method name <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request_method_to_string.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `request.method_to_string`.
///
/// import dream/http/request.{Post, method_to_string}
///
/// pub fn post_name() -> String {
///   // "POST"
///   method_to_string(Post)
/// }
/// ```
pub fn method_to_string(method: Method) -> String {
  case method {
    Get -> "GET"
    Post -> "POST"
    Put -> "PUT"
    Delete -> "DELETE"
    Patch -> "PATCH"
    Options -> "OPTIONS"
    Head -> "HEAD"
    Connect -> "CONNECT"
    Trace -> "TRACE"
    Other(name) -> name
  }
}

/// Parse a string to Method (case-insensitive)
///
/// The match ignores case for the nine standard names, so `"delete"` gives
/// `Some(Delete)`. Another valid method token (RFC 9110, section 5.6.2)
/// gives `Some(Other(name))` with the name exactly as given, so `"PURGE"`
/// gives `Some(Other("PURGE"))`. Text that is not a method token, for
/// example `""` or `"GET /"`, gives `None`.
///
/// ## Example
///
/// ### Parse a method name <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request_parse_method.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `request.parse_method`.
///
/// import dream/http/request.{type Method, parse_method}
/// import gleam/option.{type Option}
///
/// pub fn delete_method() -> Option(Method) {
///   // The match ignores case: Some(Delete)
///   parse_method("delete")
/// }
/// ```
pub fn parse_method(method_name: String) -> Option(Method) {
  case lowercase(method_name) {
    "get" -> Some(Get)
    "post" -> Some(Post)
    "put" -> Some(Put)
    "delete" -> Some(Delete)
    "patch" -> Some(Patch)
    "options" -> Some(Options)
    "head" -> Some(Head)
    "connect" -> Some(Connect)
    "trace" -> Some(Trace)
    _ -> parse_other_method(method_name)
  }
}

// Request utilities

/// Get a query parameter value from the raw query string
///
/// Properly decodes URL-encoded values (e.g., %20 → space, %26 → &)
/// Returns None if the parameter is not found.
///
/// ## Example
///
/// ### Read a query parameter <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request_get_query_param.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `request.get_query_param`.
///
/// import dream/http/request.{get_query_param}
/// import gleam/option.{type Option}
///
/// pub fn search_term() -> Option(String) {
///   let query = "q=hello%20world&page=2"
///   // The value is decoded: Some("hello world")
///   get_query_param(query, "q")
/// }
/// ```
pub fn get_query_param(query: String, name: String) -> Option(String) {
  get_query_param_recursive(split(query, "&"), name)
}

/// Check if request has a specific content type
///
/// ## Example
///
/// ### Check for JSON <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request_has_content_type.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `request.has_content_type`.
///
/// import dream/http/request.{type Request, has_content_type}
///
/// pub fn is_json(request: Request) -> Bool {
///   // True for "application/json; charset=utf-8"
///   has_content_type(request, "application/json")
/// }
/// ```
pub fn has_content_type(request: Request, content_type: String) -> Bool {
  case request.content_type {
    Some(actual_content_type) -> contains(actual_content_type, content_type)
    None -> False
  }
}

/// Check if request method matches
///
/// ## Example
///
/// ### Check for POST <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request_is_method.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `request.is_method`.
///
/// import dream/http/request.{type Request, Post, is_method}
///
/// pub fn is_post(request: Request) -> Bool {
///   // True only for a POST request
///   is_method(request, Post)
/// }
/// ```
pub fn is_method(request: Request, method: Method) -> Bool {
  request.method == method
}

/// Create a new request with updated params
///
/// ## Example
///
/// ### Set the path parameters <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request_set_params.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `request.set_params`.
///
/// import dream/http/request.{type Request, set_params}
///
/// pub fn with_user_id(request: Request) -> Request {
///   // The new request has params [#("id", "42")]
///   set_params(request, [#("id", "42")])
/// }
/// ```
pub fn set_params(
  request: Request,
  new_params: List(#(String, String)),
) -> Request {
  Request(..request, params: new_params)
}

/// Extract a path parameter by name
///
/// Returns a `PathParam` with automatic type conversion and format detection.
/// If the parameter doesn't exist, returns
/// `Error(BadRequest("Missing required path parameter: <name>"))`.
///
/// For common cases, use `get_int_param()` or `get_string_param()` instead,
/// which return `Result(Int, Error)` or `Result(String, Error)` with
/// custom error messages.
///
/// ## Examples
///
/// ### Read a path parameter <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request.gleam#L53-L61"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn read_user_id(
///   request: Request,
/// ) -> Result(#(String, Result(Int, Nil)), String) {
///   case get_param(request, "id") {
///     // param.value is "123", param.as_int is Ok(123)
///     Ok(param) -> Ok(#(param.value, param.as_int))
///     Error(reason) -> Error(get_error_message(reason))
///   }
/// }
/// ```
///
/// ### Read a format extension <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request.gleam#L65-L73"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn read_user_id_with_format(
///   request: Request,
/// ) -> Result(#(String, Option(String), Result(Int, Nil)), String) {
///   case get_param(request, "id") {
///     // param.value is "123", param.format is Some("json"), param.as_int is Ok(123)
///     Ok(param) -> Ok(#(param.value, param.format, param.as_int))
///     Error(reason) -> Error(get_error_message(reason))
///   }
/// }
/// ```
///
/// ### Read an integer parameter <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request.gleam#L77-L83"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn show_user_by_id(request: Request, _context, _services) -> Response {
///   case get_int_param(request, "id") {
///     Ok(id) -> create_text_response(ok, "User " <> int.to_string(id))
///     Error(reason) ->
///       create_json_response(bad_request, error_json(get_error_message(reason)))
///   }
/// }
/// ```
pub fn get_param(request: Request, name: String) -> Result(PathParam, Error) {
  find(request.params, name)
  |> result.map(parse_path_param)
}

/// Extract a path parameter as an integer
///
/// Returns `Error(BadRequest("Missing required path parameter: <name>"))` when the route
/// has no such parameter, the same message as `get_param`, and
/// `Error(BadRequest("<name> must be an integer"))` when the value is not an integer.
///
/// ## Examples
///
/// ### Show a user by ID <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request.gleam#L77-L83"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn show_user_by_id(request: Request, _context, _services) -> Response {
///   case get_int_param(request, "id") {
///     Ok(id) -> create_text_response(ok, "User " <> int.to_string(id))
///     Error(reason) ->
///       create_json_response(bad_request, error_json(get_error_message(reason)))
///   }
/// }
/// ```
pub fn get_int_param(request: Request, name: String) -> Result(Int, Error) {
  case get_param(request, name) {
    Ok(param) -> param_to_int(param, name)
    Error(reason) -> Error(reason)
  }
}

/// Extract a path parameter as a string
///
/// Returns `Error(BadRequest("Missing required path parameter: <name>"))` when the route
/// has no such parameter, the same message as `get_param`.
///
/// ## Examples
///
/// ### Show a user by name <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_request.gleam#L87-L93"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn show_user_by_name(request: Request, _context, _services) -> Response {
///   case get_string_param(request, "name") {
///     Ok(name) -> create_text_response(ok, "User " <> name)
///     Error(reason) ->
///       create_json_response(bad_request, error_json(get_error_message(reason)))
///   }
/// }
/// ```
pub fn get_string_param(
  request: Request,
  name: String,
) -> Result(String, Error) {
  case get_param(request, name) {
    Ok(param) -> param_to_string(param)
    Error(reason) -> Error(reason)
  }
}

fn add_chunk(
  body: BitArray,
  item: Result(BitArray, BodyReadError),
) -> Result(BitArray, BodyReadError) {
  result.map(item, append(body, _))
}

/// A valid method token that is no standard method name becomes `Other` with
/// the exact name. gleam/http checks the token rules of RFC 9110.
fn parse_other_method(method_name: String) -> Option(Method) {
  case http.parse_method(method_name) {
    Ok(_token) -> Some(Other(method_name))
    Error(Nil) -> None
  }
}

fn get_query_param_recursive(
  params: List(String),
  name: String,
) -> Option(String) {
  case params {
    [] -> None
    [param, ..rest] -> {
      let result = parse_query_pair(param, name)
      find_query_value(result, rest, name)
    }
  }
}

fn parse_query_pair(param: String, name: String) -> Option(String) {
  case split_once(param, "=") {
    Ok(#(key, value)) -> {
      // Split at the first "=" only, then decode both key and value
      let decoded_key = parse_url_component(key)
      let decoded_value = parse_url_component(value)
      match_query_key(decoded_key, name, decoded_value)
    }
    Error(Nil) -> {
      // Parameter with no value (empty string)
      let decoded_key = parse_url_component(param)
      match_query_key(decoded_key, name, "")
    }
  }
}

fn match_query_key(key: String, name: String, value: String) -> Option(String) {
  case key == name {
    True -> Some(value)
    False -> None
  }
}

/// Decode a URL-encoded component (key or value)
///
/// Handles percent-encoded sequences (e.g., %20, %26) and plus signs (+ → space)
/// Falls back to original string if decoding fails
fn parse_url_component(component: String) -> String {
  // Replace + with space (form encoding convention)
  let with_spaces = replace(component, "+", " ")

  // Decode percent-encoded sequences
  case percent_decode(with_spaces) {
    Ok(decoded) -> decoded
    Error(Nil) -> with_spaces
  }
}

// Path parameter utilities

/// Parse a path parameter string into PathParam with format detection
fn parse_path_param(raw: String) -> PathParam {
  // Split on last dot to extract format extension
  let parts = split(raw, ".")
  let #(value, format) = get_format(parts, raw)

  PathParam(
    raw: raw,
    value: value,
    format: format,
    as_int: int.parse(value),
    as_float: float.parse(value),
  )
}

fn get_format(parts: List(String), raw: String) -> #(String, Option(String)) {
  case parts {
    [base_value, extension] -> #(base_value, Some(extension))
    _ -> #(raw, None)
  }
}

fn param_to_int(param: PathParam, name: String) -> Result(Int, Error) {
  case param.as_int {
    Ok(id) -> Ok(id)
    Error(Nil) -> Error(BadRequest(name <> " must be an integer"))
  }
}

fn param_to_string(param: PathParam) -> Result(String, Error) {
  Ok(param.value)
}

fn bytes_to_text(bytes: BitArray) -> Result(String, BodyTextError) {
  to_string(bytes) |> result.replace_error(InvalidUtf8)
}

fn find_query_value(result, rest, name: String) {
  case result {
    Some(_) -> result
    None -> get_query_param_recursive(rest, name)
  }
}
