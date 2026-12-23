//// README example: examples/websocket_chat, "Pattern: Routing WebSocket
//// Messages". Parses the chat's JSON format and sends each message type to
//// its own handler.

import gleam/dynamic/decode.{type Decoder, failure, field, string, success}
import gleam/json.{parse}
import gleam/result.{replace_error}

pub type ChatEvent {
  TextMessage(user: String, text: String)
  UserJoined(user: String)
  UserLeft(user: String)
}

pub fn route_chat_event(json_text: String) -> String {
  case parse_chat_event(json_text) {
    Ok(TextMessage(user, text)) -> handle_text_message(user, text)
    Ok(UserJoined(user)) -> handle_user_joined(user)
    Ok(UserLeft(user)) -> handle_user_left(user)
    Error(Nil) -> "Unknown message"
  }
}

pub fn parse_chat_event(json_text: String) -> Result(ChatEvent, Nil) {
  parse(from: json_text, using: chat_event_decoder())
  |> replace_error(Nil)
}

fn chat_event_decoder() -> Decoder(ChatEvent) {
  use event_type <- field("type", string)
  use user <- field("user", string)
  get_event_decoder(event_type, user)
}

fn text_message_decoder(user: String) -> Decoder(ChatEvent) {
  use text <- field("text", string)
  success(TextMessage(user, text))
}

fn handle_text_message(user: String, text: String) -> String {
  user <> ": " <> text
}

fn handle_user_joined(user: String) -> String {
  user <> " joined the chat"
}

fn handle_user_left(user: String) -> String {
  user <> " left the chat"
}

fn get_event_decoder(event_type, user) {
  case event_type {
    "message" -> text_message_decoder(user)
    "joined" -> success(UserJoined(user))
    "left" -> success(UserLeft(user))
    _ -> failure(UserLeft(user), expected: "ChatEvent")
  }
}
