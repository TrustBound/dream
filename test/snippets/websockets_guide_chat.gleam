//// WebSockets guide: a chat controller
////
//// A controller that upgrades to a WebSocket and shares each message with
//// every connected user through a broadcaster, as shown in
//// docs/guides/websockets.md.

import dream/context.{type EmptyContext}
import dream/errors.{send_error_to_error}
import dream/http/request.{type Request, get_query_param}
import dream/http/response.{type Response}
import dream/servers/mist/websocket.{
  type Action, type Connection, type Message, BinaryMessage, CustomMessage,
  TextMessage, create_continuation, handle_text_send, start_websocket,
  stop_connection,
}
import dream/services/broadcaster.{
  type Broadcaster, channel_to_selector, publish, start_broadcaster, subscribe,
}
import dream_errors.{get_message}
import gleam/erlang/process.{type Selector}
import gleam/io.{println_error}
import gleam/option.{type Option, Some, unwrap}
import gleam/otp/actor.{type StartError}

pub type ChatMessage {
  ChatMessage(sender: String, content: String)
}

pub type Dependencies {
  Dependencies(user_name: String, chat_bus: Broadcaster(ChatMessage))
}

pub type Services {
  Services(chat_bus: Broadcaster(ChatMessage))
}

// Per-connection state kept by Dream
pub type ChatState {
  ChatState(user_name: String)
}

/// What one message makes the connection do. A plain function with no
/// connection, so a test can call it.
pub type Reply {
  SendText(String)
  KeepOpen
}

pub fn initialize() -> Result(Services, StartError) {
  case start_broadcaster() {
    Ok(chat_bus) -> Ok(Services(chat_bus: chat_bus))
    Error(start_error) -> Error(start_error)
  }
}

pub fn handle_chat_upgrade(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let user_name =
    get_query_param(request.query, "user")
    |> unwrap("Anonymous")

  let dependencies =
    Dependencies(user_name: user_name, chat_bus: services.chat_bus)

  start_websocket(
    request,
    dependencies: dependencies,
    on_init: handle_websocket_init,
    on_message: handle_websocket_message,
    on_close: handle_websocket_close,
  )
}

pub fn handle_websocket_init(
  dependencies: Dependencies,
  _connection: Connection,
) -> #(ChatState, Option(Selector(ChatMessage))) {
  // 1. Subscribe this connection to the broadcaster
  let channel = subscribe(dependencies.chat_bus)

  // 2. Turn channel into a Selector so we can receive messages
  let selector = channel_to_selector(channel)

  // 3. Initial state for this WebSocket connection
  let state = ChatState(user_name: dependencies.user_name)

  #(state, Some(selector))
}

pub fn reply_to(
  state: ChatState,
  message: Message(ChatMessage),
  dependencies: Dependencies,
) -> Reply {
  case message {
    // Text sent by this client: broadcast to everyone (including sender)
    TextMessage(text) -> handle_broadcast(state, dependencies, text)

    // Message broadcast from the server (via broadcaster)
    CustomMessage(chat_message) -> SendText(format_chat_message(chat_message))

    // Ignore binary for now
    BinaryMessage(_) -> KeepOpen
  }
}

pub fn handle_websocket_message(
  state: ChatState,
  message: Message(ChatMessage),
  dependencies: Dependencies,
  connection: Connection,
) -> Action(ChatState, ChatMessage) {
  case reply_to(state, message, dependencies) {
    SendText(text) -> send_or_stop(state, text, connection)
    KeepOpen -> create_continuation(state)
  }
}

pub fn handle_websocket_close(
  state: ChatState,
  dependencies: Dependencies,
) -> Nil {
  let leave_message =
    ChatMessage(
      sender: state.user_name,
      content: state.user_name <> " left the chat",
    )
  publish(dependencies.chat_bus, leave_message)
}

pub fn publish_chat_message(
  services: Services,
  sender: String,
  text: String,
) -> Nil {
  publish(services.chat_bus, ChatMessage(sender, text))
}

fn send_or_stop(
  state: ChatState,
  text: String,
  connection: Connection,
) -> Action(ChatState, ChatMessage) {
  case handle_text_send(text, connection) {
    Ok(Nil) -> create_continuation(state)
    // The client has gone away
    Error(reason) -> {
      println_error(get_message(send_error_to_error(reason)))
      stop_connection()
    }
  }
}

fn format_chat_message(chat_message: ChatMessage) -> String {
  chat_message.sender <> ": " <> chat_message.content
}

fn handle_broadcast(
  state: ChatState,
  dependencies: Dependencies,
  text: String,
) {
  let chat_message = ChatMessage(sender: state.user_name, content: text)
  publish(dependencies.chat_bus, chat_message)
  KeepOpen
}
