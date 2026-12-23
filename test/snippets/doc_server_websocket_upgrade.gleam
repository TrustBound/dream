//// Doc comment example: dream/servers/mist/websocket.upgrade_websocket

import dream/servers/mist/websocket.{
  CustomMessage, TextMessage, create_continuation, handle_text_send,
  start_websocket,
}
import gleam/option.{None}

pub fn connect(request, _context, services) {
  start_websocket(
    request,
    dependencies: services,
    on_init: init_handler,
    on_message: message_handler,
    on_close: close_handler,
  )
}

fn init_handler(_services, _connection) {
  #(0, None)
}

fn message_handler(state, message, _services, connection) {
  case message {
    TextMessage(text) -> handle_text(text, state, connection)
    CustomMessage(custom_message) ->
      handle_custom(custom_message, state, connection)
    _ -> create_continuation(state)
  }
}

fn close_handler(_state, _services) {
  Nil
}

fn handle_text(text, state, connection) {
  // Handle text message
  let _ = handle_text_send(text, connection)
  create_continuation(state + 1)
}

fn handle_custom(custom_message, state, connection) {
  // Handle custom message from selector
  let _ = handle_text_send(custom_message, connection)
  create_continuation(state)
}
