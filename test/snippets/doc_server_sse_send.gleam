//// Doc comment example: dream/servers/mist/sse.send_event

import dream/servers/mist/sse.{
  type Action, type SSEConnection, EventWriteFailed, create_continuation, event,
  handle_event, stop_connection, upgrade_to_sse,
}
import gleam/erlang/process.{type Selector, type Subject, send}
import gleam/option.{type Option, None}

pub type Greet {
  Greet
}

pub fn hello(request, _context, _services) {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: handle_init,
    on_message: handle_message,
  )
}

pub fn handle_message(
  state: Int,
  _message: Greet,
  connection: SSEConnection,
  _dependencies: Nil,
) -> Action(Int, Greet) {
  case handle_event(connection, event("hello")) {
    Ok(Nil) -> create_continuation(state)
    Error(EventWriteFailed) -> stop_connection()
  }
}

fn handle_init(
  subject: Subject(Greet),
  _dependencies: Nil,
) -> #(Int, Option(Selector(Greet))) {
  send(subject, Greet)
  #(0, None)
}
