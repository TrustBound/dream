//// Dependencies shared across requests in the websocket chat application.

import services/chat_service.{type ChatPubSub, init_chat_pubsub}

/// Application services
///
/// Holds all application-level dependencies shared across requests.
pub type Services {
  /// Provide the shared chat service to the controllers.
  Services(pubsub: ChatPubSub)
}

/// Initialize all application services
///
/// Creates and returns a Services instance with all initialized dependencies.
///
/// ## Example
///
/// ```gleam
/// import services.{initialize}
///
/// pub fn configure_application() {
///   initialize()
/// }
/// ```
pub fn initialize() -> Services {
  let pubsub = init_chat_pubsub()
  Services(pubsub: pubsub)
}
