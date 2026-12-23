//// Doc comment example: dream/servers/mist/websocket, module "Example (echo
//// chat)".

import dream/http/request.{type Request, get_query_param}
import dream/http/response.{type Response}
import dream/servers/mist/websocket.{
  type Action, type Connection, type Message, TextMessage, create_continuation,
  handle_text_send, start_websocket,
}
import gleam/erlang/process.{type Selector}
import gleam/option.{type Option, None, unwrap}

pub type Dependencies {
  Dependencies(user_name: String)
}

pub fn handle_upgrade(request: Request, _context, _services) -> Response {
  let user = get_query_param(request.query, "user")
  let user = unwrap(user, "Anonymous")
  let dependencies = Dependencies(user_name: user)

  start_websocket(
    request,
    dependencies: dependencies,
    on_init: handle_init,
    on_message: handle_message,
    on_close: handle_close,
  )
}

fn handle_init(
  _dependencies: Dependencies,
  _connection: Connection,
) -> #(String, Option(Selector(String))) {
  // Initial state is an empty string, no extra messages yet
  #("", None)
}

fn handle_message(
  state: String,
  message: Message(String),
  dependencies: Dependencies,
  connection: Connection,
) -> Action(String, String) {
  case message {
    TextMessage(text) -> {
      let reply = dependencies.user_name <> ": " <> text
      let _ = handle_text_send(reply, connection)
      create_continuation(state)
    }
    _ -> create_continuation(state)
  }
}

fn handle_close(_state: String, _dependencies: Dependencies) -> Nil {
  Nil
}
