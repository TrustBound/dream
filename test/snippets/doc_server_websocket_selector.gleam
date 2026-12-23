//// Example for the doc of `websocket.continue_connection_with_selector`.

import dream/errors.{send_error_to_error}
import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/websocket.{
  type Action, type Connection, type Message, CustomMessage, TextMessage,
  create_continuation, create_continuation_with_selector, handle_text_send,
  start_websocket, stop_connection,
}
import dream_errors.{get_message}
import gleam/erlang/process.{
  type Selector, new_selector, new_subject, select, send,
}
import gleam/io.{println_error}
import gleam/option.{type Option, None}

pub fn notifications(request: Request, _context, _services) -> Response {
  start_websocket(
    request,
    dependencies: Nil,
    on_init: start,
    on_message: handle_message,
    on_close: close,
  )
}

fn start(
  _dependencies: Nil,
  _connection: Connection,
) -> #(Nil, Option(Selector(String))) {
  #(Nil, None)
}

fn handle_message(
  state: Nil,
  message: Message(String),
  _dependencies: Nil,
  connection: Connection,
) -> Action(Nil, String) {
  case message {
    TextMessage("subscribe") -> subscribe(state)
    CustomMessage(text) -> forward(state, text, connection)
    _ -> create_continuation(state)
  }
}

fn subscribe(state: Nil) -> Action(Nil, String) {
  let notifications = new_subject()
  send(notifications, "You are subscribed")
  // From now on the loop also receives the messages sent to notifications
  let selector =
    new_selector()
    |> select(notifications)
  create_continuation_with_selector(state, selector)
}

fn forward(
  state: Nil,
  text: String,
  connection: Connection,
) -> Action(Nil, String) {
  case handle_text_send(text, connection) {
    Ok(Nil) -> create_continuation(state)
    Error(reason) -> {
      println_error(get_message(send_error_to_error(reason)))
      stop_connection()
    }
  }
}

fn close(_state: Nil, _dependencies: Nil) -> Nil {
  Nil
}
