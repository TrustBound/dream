//// Doc comment example: dream/services/broadcaster, the Broadcaster type.

import dream/servers/mist/websocket.{
  type Action, type Connection, type Message, BinaryMessage, CustomMessage,
  TextMessage, create_continuation, handle_text_send, start_websocket,
}
import dream/services/broadcaster.{
  type Broadcaster, channel_to_selector, publish, start_broadcaster, subscribe,
}
import gleam/erlang/process.{type Selector}
import gleam/option.{type Option, Some}
import gleam/otp/actor.{type StartError}
import gleam/result.{map}

pub type ChatMessage {
  ChatMessage(String)
}

// In services.gleam
pub type Services {
  Services(chat_bus: Broadcaster(ChatMessage))
}

pub fn initialize() -> Result(Services, StartError) {
  use chat_bus <- map(start_broadcaster())
  Services(chat_bus: chat_bus)
}

// Anywhere in your app
pub fn say_hello(services: Services) -> Nil {
  publish(services.chat_bus, ChatMessage("hello"))
}

/// A WebSocket that says hello to every subscriber when a client sends
/// any text, and passes each published message on to its client.
pub fn chat(request, _context, services: Services) {
  start_websocket(
    request,
    dependencies: services,
    on_init: handle_init,
    on_message: handle_message,
    on_close: handle_close,
  )
}

// In WebSocket init handler
fn handle_init(
  services: Services,
  _connection: Connection,
) -> #(Nil, Option(Selector(ChatMessage))) {
  let channel = subscribe(services.chat_bus)
  let selector = channel_to_selector(channel)
  #(Nil, Some(selector))
}

fn handle_message(
  state: Nil,
  message: Message(ChatMessage),
  services: Services,
  connection: Connection,
) -> Action(Nil, ChatMessage) {
  case message {
    TextMessage(_text) -> handle_greeting(services, state)
    CustomMessage(ChatMessage(text)) -> send_message(text, state, connection)
    BinaryMessage(_data) -> create_continuation(state)
  }
}

fn handle_close(_state: Nil, _services: Services) -> Nil {
  Nil
}

fn handle_greeting(services: Services, state) {
  say_hello(services)
  create_continuation(state)
}

fn send_message(text: String, state, connection: Connection) {
  let _ = handle_text_send(text, connection)
  create_continuation(state)
}
