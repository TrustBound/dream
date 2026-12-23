//// Coordinate the chat participants and their messages.

import dream/services/broadcaster.{type Broadcaster, start_broadcaster}
import types/chat_message.{type ChatMessage}

/// Chat PubSub service type
///
/// This is a type alias for a broadcaster specialized for chat messages.
/// The broadcaster handles all subscription and message distribution logic.
pub type ChatPubSub =
  Broadcaster(ChatMessage)

/// Initialize the chat pub/sub service
///
/// Creates a broadcaster that manages subscriptions and broadcasts messages
/// to all subscribed WebSocket connections.
///
/// ## Example
///
/// ```gleam
/// import services/chat_service.{init_chat_pubsub}
///
/// pub fn preview() {
///   init_chat_pubsub()
/// }
/// ```
pub fn init_chat_pubsub() -> ChatPubSub {
  let assert Ok(pubsub) = start_broadcaster()
  pubsub
}
