//// Post view - presentation logic for custom context example
////
//// Pure formatting functions - no Response objects.

/// Format hello world message
///
/// ```gleam
/// import views/post_view.{format_index}
///
/// pub fn render_example() {
///   format_index()
/// }
/// ```
pub fn format_index() -> String {
  "Hello, World!"
}

/// Format user and post information along with HTTP response
///
/// ```gleam
/// import views/post_view.{format_show}
///
/// pub fn render_example() {
///   format_show("Alex", "First post", "{}")
/// }
/// ```
pub fn format_show(user: String, post: String, http_body: String) -> String {
  "User: "
  <> user
  <> ", Post: "
  <> post
  <> "\n\nHTTPS Response:\n\n"
  <> http_body
}

/// Format error message
///
/// ```gleam
/// import views/post_view.{format_error}
///
/// pub fn render_example() {
///   format_error("Unknown identifier")
/// }
/// ```
pub fn format_error(error: String) -> String {
  "Error: " <> error
}
