//// Custom Services
////
//// Empty services for custom context example

/// No shared dependencies are needed by these controllers.
pub type Services {
  /// Start the router without external resources.
  Services
}

/// Prepare the shared dependencies used by the custom context controllers.
///
/// ```gleam
/// import services.{initialize_services}
///
/// pub fn configure_application() {
///   initialize_services()
/// }
/// ```
pub fn initialize_services() -> Services {
  Services
}
