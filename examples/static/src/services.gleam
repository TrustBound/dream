//// Dependencies shared across requests in the static application.

import dream/router.{type EmptyServices, EmptyServices}

/// Prepare the shared dependencies used by the static controllers.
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
