//// Doc comment examples: dream/servers/mist/websocket.send_text and
//// send_binary

import dream/errors.{send_error_to_error}
import dream/servers/mist/websocket.{
  type Action, type Connection, type Message, TextMessage, create_continuation,
  handle_binary_send, handle_text_send, start_websocket, stop_connection,
}
import dream_errors.{get_message}
import gleam/bit_array.{from_string}
import gleam/erlang/process.{type Selector}
import gleam/io.{println_error}
import gleam/option.{type Option, None}

pub fn send_greeting(state: Nil, connection: Connection) -> Action(Nil, Nil) {
  case handle_text_send("Hello!", connection) {
    Ok(Nil) -> create_continuation(state)
    Error(reason) -> {
      println_error(get_message(send_error_to_error(reason)))
      stop_connection()
    }
  }
}

pub fn send_data(
  state: Nil,
  data: BitArray,
  connection: Connection,
) -> Action(Nil, Nil) {
  case handle_binary_send(data, connection) {
    Ok(Nil) -> create_continuation(state)
    Error(reason) -> {
      println_error(get_message(send_error_to_error(reason)))
      stop_connection()
    }
  }
}

/// Answers every text message with "Hello!".
pub fn greeting(request, _context, _services) {
  start_websocket(
    request,
    dependencies: Nil,
    on_init: handle_init,
    on_message: handle_greeting_message,
    on_close: handle_close,
  )
}

/// Answers every text message with its bytes in a binary frame.
pub fn data(request, _context, _services) {
  start_websocket(
    request,
    dependencies: Nil,
    on_init: handle_init,
    on_message: handle_data_message,
    on_close: handle_close,
  )
}

fn handle_init(
  _dependencies: Nil,
  _connection: Connection,
) -> #(Nil, Option(Selector(Nil))) {
  #(Nil, None)
}

fn handle_greeting_message(
  state: Nil,
  message: Message(Nil),
  _dependencies: Nil,
  connection: Connection,
) -> Action(Nil, Nil) {
  case message {
    TextMessage(_text) -> send_greeting(state, connection)
    _ -> create_continuation(state)
  }
}

fn handle_data_message(
  state: Nil,
  message: Message(Nil),
  _dependencies: Nil,
  connection: Connection,
) -> Action(Nil, Nil) {
  case message {
    TextMessage(text) -> send_data(state, from_string(text), connection)
    _ -> create_continuation(state)
  }
}

fn handle_close(_state: Nil, _dependencies: Nil) -> Nil {
  Nil
}
