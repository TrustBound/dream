//// README: WebSockets
////
//// A controller that upgrades to a WebSocket and echoes each text message
//// with the user's name, as shown in the root README.

import dream/http/request.{type Request, get_query_param}
import dream/servers/mist/websocket.{
  type Action, type Connection, type Message, TextMessage, create_continuation,
  handle_text_send, start_websocket,
}
import gleam/erlang/process.{type Selector}
import gleam/option.{type Option, None, unwrap}

pub type Dependencies {
  Dependencies(user_name: String)
}

pub fn chat(request, _context, _services) {
  start_websocket(
    request,
    dependencies: make_dependencies(request),
    on_init: handle_init,
    on_message: handle_message,
    on_close: handle_close,
  )
}

fn make_dependencies(request: Request) -> Dependencies {
  let user_name =
    get_query_param(request.query, "user")
    |> unwrap("guest")
  Dependencies(user_name:)
}

fn handle_init(
  _deps: Dependencies,
  _connection: Connection,
) -> #(Nil, Option(Selector(Nil))) {
  #(Nil, None)
}

fn handle_message(
  state: Nil,
  message: Message(Nil),
  deps: Dependencies,
  connection: Connection,
) -> Action(Nil, Nil) {
  case message {
    TextMessage(text) -> {
      let _ = handle_text_send(deps.user_name <> ": " <> text, connection)
      create_continuation(state)
    }
    _ -> create_continuation(state)
  }
}

fn handle_close(_state: Nil, _deps: Dependencies) -> Nil {
  Nil
}
