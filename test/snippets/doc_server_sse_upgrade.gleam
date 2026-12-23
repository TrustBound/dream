//// Doc comment example: dream/servers/mist/sse.upgrade_to_sse

import dream/servers/mist/sse.{
  create_continuation, event, handle_event, upgrade_to_sse,
}
import gleam/erlang/process.{send}
import gleam/option.{None}

pub type Tick {
  Tick
}

pub fn events(request, _context, services) {
  upgrade_to_sse(
    request,
    dependencies: services,
    on_init: init_handler,
    on_message: message_handler,
  )
}

fn init_handler(subject, _services) {
  send(subject, Tick)
  #(0, None)
}

fn message_handler(state, _message, connection, _services) {
  let _ = handle_event(connection, event("ping"))
  create_continuation(state + 1)
}
