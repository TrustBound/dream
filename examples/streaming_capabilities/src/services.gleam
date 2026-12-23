//// Dependencies shared across requests in the streaming capabilities application.

/// Streaming handlers use the request body directly and need no shared state.
pub type Services {
  /// Start the router without external resources.
  Services
}

/// Build the initial state used by the application.
///
/// ```gleam
/// import services.{new}
///
/// pub fn configure_application() {
///   new()
/// }
/// ```
pub fn new() -> Services {
  Services
}
