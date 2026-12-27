//// README example: examples/websocket_chat, "Why No Closures?". This is the
//// pattern to avoid: the handlers are closures that capture `user` and
//// `services` from the controller.

import dream/context.{type EmptyContext}
import dream/http/request.{type Request, get_query_param}
import dream/http/response.{type Response}
import dream/servers/mist/websocket.{
  BinaryMessage, CustomMessage, TextMessage, create_continuation,
  handle_text_send, start_websocket,
}
import dream/services/broadcaster.{
  type Broadcaster, channel_to_selector, publish, subscribe,
}
import gleam/option.{Some, unwrap}

pub type Services {
  Services(pubsub: Broadcaster(String))
}

pub fn handle_upgrade(
  request: Request,
  _context: EmptyContext,
  services: Services,
) -> Response {
  let user = unwrap(get_query_param(request.query, "user"), "Anonymous")

  // ❌ BAD: each handler captures `user` and `services` from this scope
  start_websocket(
    request,
    dependencies: Nil,
    on_init: fn(_dependencies, _connection) {
      let channel = subscribe(services.pubsub)
      #(user, Some(channel_to_selector(channel)))
    },
    on_message: fn(state, message, _dependencies, connection) {
      handle_chat(message, services, user, state, connection)
    },
    on_close: fn(_state, _dependencies) {
      publish(services.pubsub, user <> " left")
    },
  )
}

fn handle_chat(message, services: Services, user, state, connection) {
  case message {
    TextMessage(text) -> handle_chat_text(services, user, text, state)
    CustomMessage(chat_line) -> send_line(chat_line, connection, state)
    BinaryMessage(_) -> create_continuation(state)
  }
}

fn handle_chat_text(services: Services, user, text, state) {
  publish(services.pubsub, user <> ": " <> text)
  create_continuation(state)
}

fn send_line(chat_line, connection, state) {
  let _ = handle_text_send(chat_line, connection)
  create_continuation(state)
}
