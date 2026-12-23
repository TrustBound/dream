//// Messages broadcast when users join, speak or leave.

/// Chat message types
///
/// Types representing chat events and messages in the WebSocket chat application.
pub type ChatMessage {
  /// Relay a participant's message to the other subscribers.
  TextMessage(user: String, text: String)
  /// Notify subscribers of a new participant.
  UserJoined(user: String)
  /// Notify subscribers that a participant left.
  UserLeft(user: String)
}
