//// API view - presentation logic for rate limiter example
////
//// Pure formatting functions - no Response objects.

/// Format API endpoint message
///
/// ```gleam
/// import views/api_view.{format_index}
///
/// pub fn render_example() {
///   format_index()
/// }
/// ```
pub fn format_index() -> String {
  "API endpoint - try making multiple requests!\n\nTry running:\n  for i in {1..15}; do curl http://localhost:3000/api; echo \"\"; done"
}

/// Format rate limit status message
///
/// ```gleam
/// import views/api_view.{format_status}
///
/// pub fn render_example() {
///   format_status()
/// }
/// ```
pub fn format_status() -> String {
  "Rate Limiter Status\n\nThis endpoint is rate-limited.\nCheck the X-RateLimit-* headers in the response."
}

/// Format welcome message
///
/// ```gleam
/// import views/api_view.{format_welcome}
///
/// pub fn render_example() {
///   format_welcome()
/// }
/// ```
pub fn format_welcome() -> String {
  "Welcome to the Rate Limiter Example!\n\nEndpoints:\n  GET /      - This welcome page (no rate limit)\n  GET /api   - Rate-limited API endpoint\n  GET /api/status - Rate limit status (also rate-limited)\n\nThe rate limiter counts the requests of each client in ETS tables\n(via dream_ets) that one process owns for the life of the app.\nTry making multiple rapid requests to /api to see it in action!"
}
