//// A protocol upgrade is data owned by its response. Constructing the
//// response needs no socket or mutable process dictionary.

import dream/http/request.{type Request}
import dream/http/response.{Upgrade}
import dream/servers/mist/sse.{
  type SSEConnection, stop_connection, upgrade_to_sse,
}
import gleam/erlang/process.{type Subject}
import gleam/option.{None}

pub fn has_pending_events(request: Request) -> Bool {
  let response =
    upgrade_to_sse(
      request: request,
      dependencies: Nil,
      on_init: init_events,
      on_message: handle_event,
    )
  case response.body {
    Upgrade(_) -> True
    _ -> False
  }
}

fn init_events(_subject: Subject(String), _dependencies: Nil) {
  #(Nil, None)
}

fn handle_event(
  _state: Nil,
  _message: String,
  _connection: SSEConnection,
  _dependencies: Nil,
) {
  stop_connection()
}
