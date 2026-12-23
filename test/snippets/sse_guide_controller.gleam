//// SSE guide: a ticker controller
////
//// A controller that upgrades to SSE and sends a "tick" event every second,
//// as shown in docs/guides/sse.md.

import dream/http/header.{get_header}
import dream/http/request.{type Request}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{unauthorized}
import dream/servers/mist/sse.{
  type Action, type Event, type SSEConnection, EventWriteFailed,
  create_continuation, event, handle_event, set_event_id, set_event_name,
  stop_connection, upgrade_to_sse,
}
import gleam/erlang/process.{type Selector, type Subject, send, send_after}
import gleam/int.{to_string}
import gleam/option.{type Option, None, Some}

pub type Dependencies {
  Dependencies(counter_start: Int)
}

pub type Tick {
  Tick
}

pub type State {
  State(count: Int, self: Subject(Tick))
}

pub fn handle_events(request: Request, _context, _services) -> Response {
  let dependencies = Dependencies(counter_start: 0)

  upgrade_to_sse(
    request,
    dependencies: dependencies,
    on_init: handle_init,
    on_message: handle_message,
  )
}

pub fn handle_init(
  subject: Subject(Tick),
  dependencies: Dependencies,
) -> #(State, Option(Selector(Tick))) {
  // Send the first tick to start the loop
  send(subject, Tick)
  #(State(count: dependencies.counter_start, self: subject), None)
}

pub fn tick_event(count: Int) -> Event {
  event("{\"count\": " <> to_string(count) <> "}")
  |> set_event_name("tick")
  |> set_event_id(to_string(count))
}

pub fn handle_private_events(request: Request, context, services) -> Response {
  // Decide before the upgrade: a refused client gets a normal answer
  case get_header(request.headers, "Authorization") {
    Some("Bearer secret-token") -> handle_events(request, context, services)
    _ -> create_text_response(unauthorized, "Unauthorized")
  }
}

fn handle_message(
  state: State,
  _message: Tick,
  connection: SSEConnection,
  _dependencies: Dependencies,
) -> Action(State, Tick) {
  case handle_event(connection, tick_event(state.count)) {
    Ok(Nil) -> {
      // Schedule the next tick
      send_after(state.self, 1000, Tick)
      create_continuation(State(..state, count: state.count + 1))
    }
    // The client has gone away, so stop the actor
    Error(EventWriteFailed) -> stop_connection()
  }
}
