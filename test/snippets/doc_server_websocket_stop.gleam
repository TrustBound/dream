//// Example for the doc of `websocket.stop_connection`.

import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/websocket.{
  type Action, type Connection, type Message, TextMessage, create_continuation,
  start_websocket, stop_connection,
}
import gleam/erlang/process.{type Selector}
import gleam/option.{type Option, None}

pub fn conversation(request: Request, _context, _services) -> Response {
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
) -> #(Nil, Option(Selector(Nil))) {
  #(Nil, None)
}

fn handle_message(
  state: Nil,
  message: Message(Nil),
  _dependencies: Nil,
  _connection: Connection,
) -> Action(Nil, Nil) {
  case message {
    // The client sent "bye": stop the loop, and the server closes the socket
    TextMessage("bye") -> stop_connection()
    _ -> create_continuation(state)
  }
}

fn close(_state: Nil, _dependencies: Nil) -> Nil {
  Nil
}
