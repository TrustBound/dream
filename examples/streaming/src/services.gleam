//// Streaming Services
////
//// Empty services for streaming example

import dream/router.{type EmptyServices, EmptyServices}

/// Prepare the shared dependencies used by the streaming controllers.
///
/// ```gleam
/// import services.{initialize_services}
///
/// pub fn configure_application() {
///   initialize_services()
/// }
/// ```
pub fn initialize_services() -> EmptyServices {
  EmptyServices
}
