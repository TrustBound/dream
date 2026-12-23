//// Handle the upgrade and route incoming WebSocket messages.

import dream/context.{type EmptyContext}
import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/websocket.{
  type Action, type Connection, type Message, BinaryMessage, CustomMessage,
  create_continuation, handle_text_send, start_websocket,
}
import dream/services/broadcaster.{channel_to_selector, publish, subscribe}
import gleam/erlang/process.{type Selector}
import gleam/json.{type Json, object, string, to_string}
import gleam/option.{type Option, Some, unwrap}
import services.{type Services}
import types/chat_message.{type ChatMessage, TextMessage, UserJoined, UserLeft}

/// Dependencies for WebSocket handlers
///
/// Wraps user and services to pass them through to handlers.
type ChatDependencies {
  ChatDependencies(user: String, services: Services)
}

/// Handle WebSocket upgrade request for chat
///
/// Upgrades the HTTP request to a WebSocket connection and sets up
/// pub/sub messaging for the chat room.
///
/// ```gleam
/// import controllers/chat.{handle_chat_upgrade}
///
/// pub fn preview(request, context, services) {
///   handle_chat_upgrade(request, context, services)
/// }
/// ```
pub fn handle_chat_upgrade(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let user = request.get_query_param(request.query, "user")
  let user = unwrap(user, "Anonymous")

  let dependencies = ChatDependencies(user: user, services: services)

  start_websocket(
    request,
    dependencies: dependencies,
    on_init: handle_websocket_init,
    on_message: handle_websocket_message,
    on_close: handle_websocket_close,
  )
}

/// Initialize WebSocket connection
///
/// Subscribes to the broadcaster and notifies other users of join.
fn handle_websocket_init(
  dependencies: ChatDependencies,
  _connection: Connection,
) -> #(String, Option(Selector(ChatMessage))) {
  let ChatDependencies(user: user, services: services) = dependencies

  // 1. Subscribe to broadcaster
  let channel = subscribe(services.pubsub)

  // 2. Create selector for chat messages
  let selector = channel_to_selector(channel)

  // 3. Notify join
  publish(services.pubsub, UserJoined(user))

  // Initial state is the username
  #(user, Some(selector))
}

/// Handle WebSocket messages
///
/// Processes text messages from the client and custom messages from the broadcaster.
fn handle_websocket_message(
  state: String,
  message: Message(ChatMessage),
  dependencies: ChatDependencies,
  connection: Connection,
) -> Action(String, ChatMessage) {
  case message {
    websocket.TextMessage(text) -> handle_chat_text(dependencies, state, text)
    CustomMessage(chat_message) ->
      send_chat_message(chat_message, state, connection)
    BinaryMessage(_) -> create_continuation(state)
  }
}

/// Format a chat message to JSON
fn format_chat_message_to_json(chat_message: ChatMessage) -> Json {
  case chat_message {
    TextMessage(user, text) ->
      object([
        #("type", string("message")),
        #("user", string(user)),
        #("text", string(text)),
      ])
    UserJoined(user) ->
      object([
        #("type", string("joined")),
        #("user", string(user)),
      ])
    UserLeft(user) ->
      object([
        #("type", string("left")),
        #("user", string(user)),
      ])
  }
}

/// Handle WebSocket close
///
/// Notifies other users when a user leaves.
fn handle_websocket_close(
  state: String,
  dependencies: ChatDependencies,
) -> Nil {
  let ChatDependencies(services: services, ..) = dependencies
  publish(services.pubsub, UserLeft(state))
}

fn handle_chat_text(
  dependencies: ChatDependencies,
  state: String,
  text: String,
) {
  // Broadcast user message
  publish(dependencies.services.pubsub, TextMessage(state, text))
  create_continuation(state)
}

fn send_chat_message(
  chat_message: ChatMessage,
  state: String,
  connection: Connection,
) {
  // Received from PubSub, send to client
  let json_message = format_chat_message_to_json(chat_message)
  let _ = handle_text_send(to_string(json_message), connection)
  create_continuation(state)
}
