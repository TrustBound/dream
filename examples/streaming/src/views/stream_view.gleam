//// Stream view - presentation logic for streaming example
////
//// Pure formatting functions - no Response objects.

/// Format index/welcome message
///
/// ```gleam
/// import views/stream_view.{format_index}
///
/// pub fn render_example() {
///   format_index()
/// }
/// ```
pub fn format_index() -> String {
  "Streaming Example Server\n\n"
  <> "Routes:\n"
  <> "  GET /stream - Stream a response from httpbin.org\n"
  <> "  GET /fetch - Fetch and return a response from httpbin.org\n"
}

/// Format streaming response
///
/// ```gleam
/// import views/stream_view.{format_stream}
///
/// pub fn render_example() {
///   format_stream("Hello")
/// }
/// ```
pub fn format_stream(body: String) -> String {
  "Streaming response:\n\n" <> body
}

/// Format fetched response
///
/// ```gleam
/// import views/stream_view.{format_fetch}
///
/// pub fn render_example() {
///   format_fetch("Hello")
/// }
/// ```
pub fn format_fetch(body: String) -> String {
  "Fetched response:\n\n" <> body
}

/// Format error message
///
/// ```gleam
/// import views/stream_view.{format_error}
///
/// pub fn render_example() {
///   format_error("Unknown identifier")
/// }
/// ```
pub fn format_error(error: String) -> String {
  "Error: " <> error
}
