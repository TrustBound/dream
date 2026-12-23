//// Secure static file serving
////
//// Guide: [Send responses, cookies and files](https://hexdocs.pm/dream/3.0.0/guides/responses.html).
////
//// Serve files from disk with built-in security. Handles CSS, JavaScript, images,
//// and any other static assets your application needs.
////
//// ## Quick Setup
////
//// ### Serve assets <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_core_static.gleam#L3-L37"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// import dream/controllers/static.{default_config, serve}
//// import dream/http/error.{get_error_message}
//// import dream/http/request.{type Request, Get, get_param}
//// import dream/http/response.{type Response, create_json_response}
//// import dream/http/status.{bad_request}
//// import dream/router.{route, router}
//// import gleam/json.{object, string, to_string}
////
//// pub fn serve_assets(request: Request, context, services) -> Response {
////   case get_param(request, "path") {
////     // param.raw keeps the file extension
////     Ok(param) ->
////       serve(
////         request: request,
////         context: context,
////         services: services,
////         root: "./public",
////         filepath: param.raw,
////         config: default_config(),
////       )
////     Error(reason) ->
////       create_json_response(bad_request, error_json(get_error_message(reason)))
////   }
//// }
////
//// // In your router:
//// pub fn asset_router() {
////   router()
////   |> route(
////     method: Get,
////     path: "/assets/**path",
////     controller: serve_assets,
////     middleware: [],
////   )
//// }
//// ```
////
//// ## Security
////
//// Built-in protection against:
//// - Path traversal attacks (`../../../etc/passwd`)
//// - Absolute path access (`/etc/passwd`)
//// - Directory escaping
////
//// Files outside the root directory return 404, never errors that reveal filesystem structure.
////
//// ## Features
////
//// - **MIME type detection** - Automatic content-type headers
//// - **Exact bytes** - A text file is sent as `Text`, and any other file,
////   such as an image, as `Bytes` with its exact bytes
//// - **Index serving** - Serves `index.html` for directory requests
//// - **Directory listing** - Optional file browser (disabled by default).
////   File names and the request path are HTML-escaped, and each link is
////   percent-encoded
//// - **Custom 404s** - Use your own not-found handler
//// Control how directories and missing files are handled.
//// - Serves `index.html` for directories
//// - No directory listing
//// - Standard 404 response for missing files
//// Shows a file browser when a directory has no `index.html`. Use this for
//// development or when you want users to browse files. Don't enable in production
//// unless you specifically want directory browsing.

import dream/http/header.{Header}
import dream/http/request.{type Request}
import dream/http/response.{type Response, File, Response, Text}
import gleam/int.{bitwise_and, to_base16, to_string}
import gleam/io.{println_error}
import gleam/list.{map, sort}
import gleam/option.{type Option, None, Some}
import gleam/string.{
  compare, concat, contains, from_utf_codepoints, join, pad_start, replace,
  split_once, starts_with, to_utf_codepoints, utf_codepoint_to_int,
}
import marceau.{extension_to_mime_type}
import simplifile.{
  type FileError, Enoent, Enotdir, describe_error, file_info, file_info_type,
  is_directory, read_directory,
}

/// Configuration for static file serving
///
pub type Config(context, services) {
  /// Select directory listing, index lookup and the handler for missing files.
  Config(
    /// Whether to serve index.html for directory requests
    serve_index: Bool,
    /// Whether to allow directory listing when no index.html exists
    allow_directory_listing: Bool,
    /// Custom 404 handler (None = default 404 response)
    not_found_handler: Option(fn(Request, context, services) -> Response),
  )
}

/// Default configuration with secure settings
///
/// ## Example
///
/// ### Use the default configuration <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_core_static_default_config.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `static.default_config`.
///
/// import dream/controllers/static.{type Config, default_config}
///
/// pub fn asset_config() -> Config(context, services) {
///   // serve_index: True, allow_directory_listing: False, not_found_handler: None
///   default_config()
/// }
/// ```
pub fn default_config() -> Config(context, services) {
  Config(
    serve_index: True,
    allow_directory_listing: False,
    not_found_handler: None,
  )
}

/// Enable directory listing
///
/// ## Example
///
/// ### Allow directory listings <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_core_static_with_directory_listing.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `static.with_directory_listing`.
///
/// import dream/controllers/static.{
///   type Config, default_config, set_directory_listing,
/// }
///
/// pub fn listing_config() -> Config(context, services) {
///   // allow_directory_listing: True
///   default_config()
///   |> set_directory_listing()
/// }
/// ```
pub fn set_directory_listing(
  config: Config(context, services),
) -> Config(context, services) {
  Config(..config, allow_directory_listing: True)
}

/// Set custom 404 handler
///
/// ## Example
///
/// ### Answer a missing file <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_core_static_with_custom_404.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `static.with_custom_404`.
///
/// import dream/controllers/static.{default_config, serve, set_custom_404}
/// import dream/http/request.{type Request}
/// import dream/http/response.{type Response, create_text_response}
/// import dream/http/status.{not_found}
///
/// pub fn download(request: Request, filepath: String) -> Response {
///   let config =
///     default_config()
///     |> set_custom_404(missing_file)
///   // A file that is not in ./downloads gets the "No such file" response
///   serve(
///     request: request,
///     context: Nil,
///     services: Nil,
///     root: "./downloads",
///     filepath: filepath,
///     config: config,
///   )
/// }
///
/// fn missing_file(_request: Request, _context, _services) -> Response {
///   create_text_response(not_found, "No such file")
/// }
/// ```
pub fn set_custom_404(
  config: Config(context, services),
  handler: fn(Request, context, services) -> Response,
) -> Config(context, services) {
  Config(..config, not_found_handler: Some(handler))
}

/// Disable automatic index.html serving
///
/// ## Example
///
/// ### Turn off index files <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_core_static_without_index.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `static.without_index`.
///
/// import dream/controllers/static.{type Config, default_config, remove_index}
///
/// pub fn no_index_config() -> Config(context, services) {
///   // serve_index: False
///   default_config()
///   |> remove_index()
/// }
/// ```
pub fn remove_index(
  config: Config(context, services),
) -> Config(context, services) {
  Config(..config, serve_index: False)
}

/// Serve static files from a directory
///
/// Security:
/// - Prevents path traversal attacks (../)
/// - Validates paths stay within root directory
/// - Returns 404 for files outside root
///
/// Usage:
///
/// ### Serve public files <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_core_static_serve.gleam#L3-L25"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/controllers/static.{default_config, serve}
/// import dream/http/error.{get_error_message}
/// import dream/http/request.{type Request, get_param}
/// import dream/http/response.{type Response, create_json_response}
/// import dream/http/status.{bad_request}
/// import gleam/json.{object, string, to_string}
///
/// pub fn serve_public(request: Request, context, services) -> Response {
///   case get_param(request, "filepath") {
///     // param.raw keeps the file extension
///     Ok(param) ->
///       serve(
///         request: request,
///         context: context,
///         services: services,
///         root: "./public",
///         filepath: param.raw,
///         config: default_config(),
///       )
///     Error(reason) ->
///       create_json_response(bad_request, error_json(get_error_message(reason)))
///   }
/// }
/// ```
///
/// Guide: [Send responses, cookies and files](https://hexdocs.pm/dream/3.0.0/guides/responses.html).
pub fn serve(
  request request: Request,
  context context: context,
  services services: services,
  root root: String,
  filepath filepath: String,
  config config: Config(context, services),
) -> Response {
  // Validate path safety
  case is_safe_path(filepath) {
    False -> handle_not_found(request, context, services, config)
    True ->
      handle_validated_path(request, context, services, root, filepath, config)
  }
}

fn handle_validated_path(
  request: Request,
  context: context,
  services: services,
  root: String,
  filepath: String,
  config: Config(context, services),
) -> Response {
  let full_path = get_file_path(root, filepath)

  case load_file_size(full_path) {
    Some(size) -> build_file_response(full_path, size)
    _ ->
      handle_directory_or_missing(request, context, services, full_path, config)
  }
}

fn handle_directory_or_missing(
  request: Request,
  context: context,
  services: services,
  path: String,
  config: Config(context, services),
) -> Response {
  case is_accessible(is_directory(path)) {
    True -> handle_directory(request, context, services, path, config)
    _ -> handle_not_found(request, context, services, config)
  }
}

fn handle_directory(
  request: Request,
  context: context,
  services: services,
  directory: String,
  config: Config(context, services),
) -> Response {
  case config.serve_index {
    True -> {
      handle_index_request(request, context, services, directory, config)
    }
    False -> handle_no_index(request, context, services, directory, config)
  }
}

fn handle_no_index(
  request: Request,
  context: context,
  services: services,
  directory: String,
  config: Config(context, services),
) -> Response {
  case config.allow_directory_listing {
    True -> build_directory_listing(directory, request.path)
    False -> handle_not_found(request, context, services, config)
  }
}

fn find_index(directory: String) -> Result(Response, Nil) {
  let index_path = directory <> "/index.html"
  case load_file_size(index_path) {
    Some(size) -> Ok(build_file_response(index_path, size))
    _ -> Error(Nil)
  }
}

fn build_file_response(filepath: String, size: Int) -> Response {
  let mime = get_mime_type(filepath)
  Response(
    status: 200,
    body: File(filepath),
    headers: [
      Header("Content-Type", mime),
      Header("Content-Length", to_string(size)),
    ],
    cookies: [],
    content_type: Some(mime),
  )
}

fn build_directory_listing(
  directory: String,
  request_path: String,
) -> Response {
  case read_directory(directory) {
    Ok(entries) -> {
      let sorted = sort(entries, compare)
      let html = build_directory_html(request_path, sorted)
      build_html_response(html)
    }
    Error(reason) -> handle_unreadable_path(reason)
  }
}

fn build_html_response(html: String) -> Response {
  Response(
    status: 200,
    body: Text(html),
    headers: [Header("Content-Type", "text/html; charset=utf-8")],
    cookies: [],
    content_type: Some("text/html; charset=utf-8"),
  )
}

fn build_directory_html(path: String, entries: List(String)) -> String {
  let title = "Index of " <> serialize_html(path)
  let header = "<!DOCTYPE html>
<html>
<head>
  <title>" <> title <> "</title>
  <style>
    body { font-family: system-ui, sans-serif; max-width: 800px; margin: 40px auto; padding: 20px; }
    h1 { border-bottom: 1px solid #ccc; padding-bottom: 10px; }
    ul { list-style: none; padding: 0; }
    li { padding: 8px; border-bottom: 1px solid #eee; }
    li:hover { background: #f5f5f5; }
    a { text-decoration: none; color: #0066cc; }
    a:hover { text-decoration: underline; }
  </style>
</head>
<body>
  <h1>" <> title <> "</h1>
  <ul>
    <li><a href=\"../\">../</a></li>"

  let items =
    entries
    |> map(format_directory_entry)
    |> join("\n")

  let footer =
    "
  </ul>
</body>
</html>"

  header <> "\n" <> items <> footer
}

fn handle_not_found(
  request: Request,
  context: context,
  services: services,
  config: Config(context, services),
) -> Response {
  case config.not_found_handler {
    Some(handler) -> handler(request, context, services)
    None -> default_404()
  }
}

fn default_404() -> Response {
  Response(
    status: 404,
    body: Text("<h1>404 Not Found</h1>"),
    headers: [Header("Content-Type", "text/html; charset=utf-8")],
    cookies: [],
    content_type: Some("text/html; charset=utf-8"),
  )
}

/// Validate path doesn't escape root directory
fn is_safe_path(filepath: String) -> Bool {
  // Reject paths with ..
  !contains(filepath, "..")
  // Reject absolute paths (but allow empty string for root)
  && !starts_with(filepath, "/")
}

/// Detect MIME type from file extension using marceau library
fn get_mime_type(filepath: String) -> String {
  extension_to_mime_type(get_last_dot_segment(filepath))
}

/// The text after the last `.` in `text`, or all of `text` when it has no
/// `.`. A file without an extension gets `application/octet-stream` from
/// marceau.
fn get_last_dot_segment(text: String) -> String {
  case split_once(text, ".") {
    Ok(#(_before, after)) -> get_last_dot_segment(after)
    Error(Nil) -> text
  }
}

/// Escapes the characters that have a meaning in HTML text and in a quoted
/// attribute value.
fn serialize_html(text: String) -> String {
  text
  |> replace("&", "&amp;")
  |> replace("<", "&lt;")
  |> replace(">", "&gt;")
  |> replace("\"", "&quot;")
  |> replace("'", "&#39;")
}

/// Percent-encodes a file name for use as a relative URL path segment
/// (RFC 3986 section 2.1). Each byte of the UTF-8 name that is not an
/// unreserved character (letters, digits, `-`, `.`, `_` and `~`) becomes
/// `%` and two upper case hex digits, so the name can never end the
/// attribute or become a scheme or a path separator.
fn serialize_component(name: String) -> String {
  name
  |> to_utf_codepoints
  |> map(serialize_codepoint)
  |> concat
}

fn serialize_codepoint(codepoint: UtfCodepoint) -> String {
  case is_unreserved(utf_codepoint_to_int(codepoint)) {
    True -> from_utf_codepoints([codepoint])
    False -> serialize_bytes(<<codepoint:utf8_codepoint>>, "")
  }
}

fn serialize_bytes(bytes: BitArray, encoded: String) -> String {
  case bytes {
    <<byte, rest:bytes>> ->
      serialize_bytes(
        rest,
        encoded <> "%" <> pad_start(to_base16(byte), to: 2, with: "0"),
      )
    _ -> encoded
  }
}

/// The unreserved characters of RFC 3986 section 2.3: `A` to `Z`, `a` to
/// `z`, `0` to `9`, `-`, `.`, `_` and `~`.
fn is_unreserved(codepoint: Int) -> Bool {
  is_ascii_alphanumeric(codepoint) || is_unreserved_punctuation(codepoint)
}

fn is_ascii_alphanumeric(codepoint: Int) -> Bool {
  is_ascii_letter(codepoint) || is_in_range(codepoint, 0x30, 0x39)
}

fn is_ascii_letter(codepoint: Int) -> Bool {
  is_in_range(codepoint, 0x41, 0x5A) || is_in_range(codepoint, 0x61, 0x7A)
}

fn is_in_range(value: Int, low: Int, high: Int) -> Bool {
  value >= low && value <= high
}

fn is_unreserved_punctuation(codepoint: Int) -> Bool {
  case codepoint {
    0x2D | 0x2E | 0x5F | 0x7E -> True
    _ -> False
  }
}

fn format_directory_entry(entry: String) -> String {
  "    <li><a href=\""
  <> serialize_component(entry)
  <> "\">"
  <> serialize_html(entry)
  <> "</a></li>"
}

// Leave file contents on disk. The transport opens the file only after
// middleware accepts the response. A file with no read bits is private.
fn load_file_size(path: String) -> Option(Int) {
  case file_info(path) {
    Ok(info) -> load_readable_size(info)
    Error(reason) -> {
      handle_file_error(reason)
      None
    }
  }
}

fn load_readable_size(info) {
  case file_info_type(info), bitwise_and(info.mode, 0o444) {
    simplifile.File, bits if bits != 0 -> Some(info.size)
    _, _ -> None
  }
}

fn is_accessible(result: Result(Bool, FileError)) -> Bool {
  case result {
    Ok(value) -> value
    Error(reason) -> {
      handle_file_error(reason)
      False
    }
  }
}

// Keep private paths out of responses and logs. A missing entry is normal.
fn handle_file_error(reason: FileError) -> Nil {
  case reason {
    Enoent | Enotdir -> Nil
    other ->
      println_error("Static file access failed: " <> describe_error(other))
  }
}

fn handle_unreadable_path(reason: FileError) -> Response {
  handle_file_error(reason)
  default_404()
}

fn get_file_path(root: String, filepath: String) {
  case filepath {
    "" -> root
    _ -> root <> "/" <> filepath
  }
}

fn handle_index_request(
  request: Request,
  context: context,
  services: services,
  directory: String,
  config: Config(context, services),
) {
  case find_index(directory) {
    Ok(response) -> response
    Error(Nil) -> handle_no_index(request, context, services, directory, config)
  }
}
