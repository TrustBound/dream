//// README example: examples/websocket_chat, "Pattern: Authentication in
//// WebSocket". The controller checks a token before it upgrades the
//// connection, and returns 401 when the token is missing or unknown.

import dream/http/request.{type Request, get_query_param}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{unauthorized}
import dream/servers/mist/websocket.{
  type Action, type Connection, type Message, BinaryMessage, CustomMessage,
  TextMessage, create_continuation, handle_text_send, start_websocket,
}
import gleam/erlang/process.{type Selector}
import gleam/option.{type Option, None, to_result}
import gleam/result.{try}

pub type Dependencies {
  Dependencies(user: String)
}

pub fn handle_upgrade(
  request: Request,
  _context: context,
  _services: services,
) -> Response {
  case authenticate(request) {
    Ok(user) -> upgrade_for_user(request, user)
    Error(Nil) -> create_text_response(unauthorized, "Invalid auth token")
  }
}

pub fn authenticate(request: Request) -> Result(String, Nil) {
  get_query_param(request.query, "token")
  |> to_result(Nil)
  |> try(user_for_token)
}

fn user_for_token(token: String) -> Result(String, Nil) {
  case token {
    "token-for-ada" -> Ok("ada")
    _ -> Error(Nil)
  }
}

fn upgrade_for_user(request: Request, user: String) -> Response {
  start_websocket(
    request,
    dependencies: Dependencies(user: user),
    on_init: handle_init,
    on_message: handle_message,
    on_close: handle_close,
  )
}

fn handle_init(
  dependencies: Dependencies,
  _connection: Connection,
) -> #(String, Option(Selector(String))) {
  #(dependencies.user, None)
}

fn handle_message(
  state: String,
  message: Message(String),
  _dependencies: Dependencies,
  connection: Connection,
) -> Action(String, String) {
  case message {
    TextMessage(text) -> {
      let _ = handle_text_send(state <> ": " <> text, connection)
      create_continuation(state)
    }
    BinaryMessage(_) | CustomMessage(_) -> create_continuation(state)
  }
}

fn handle_close(_state: String, _dependencies: Dependencies) -> Nil {
  Nil
}
