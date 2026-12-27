//// Subscribe a connection to timer ticks and send counter events.

import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/sse.{
  type Action, type SSEConnection, create_continuation, event, handle_event,
  set_event_id, set_event_name, upgrade_to_sse,
}
import gleam/erlang/process.{type Selector, type Subject, send, send_after}
import gleam/int.{to_string}
import gleam/option.{type Option, None}
import services.{type Services, type TickMessage, Tick}

/// Initial counter settings for a newly connected event stream.
pub type Dependencies {
  /// Build the starting values for the event stream.
  Dependencies(counter_start: Int)
}

/// The current count and the subject receiving ticks for this connection.
pub type State {
  /// Build the next counter state from a tick.
  State(count: Int, self: Subject(TickMessage))
}

/// Send counter updates as ordinary server-sent events.
///
/// ```gleam
/// import controllers/sse_controller.{handle_events}
///
/// pub fn handle_request(request, context, services) {
///   handle_events(request, context, services)
/// }
/// ```
pub fn handle_events(
  request: Request,
  _context,
  _services: Services,
) -> Response {
  let deps = Dependencies(counter_start: 0)

  upgrade_to_sse(
    request,
    dependencies: deps,
    on_init: handle_init,
    on_message: handle_message,
  )
}

/// Send counter updates with an explicit event name.
///
/// ```gleam
/// import controllers/sse_controller.{handle_named_events}
///
/// pub fn handle_request(request, context, services) {
///   handle_named_events(request, context, services)
/// }
/// ```
pub fn handle_named_events(
  request: Request,
  _context,
  _services: Services,
) -> Response {
  let deps = Dependencies(counter_start: 0)

  upgrade_to_sse(
    request,
    dependencies: deps,
    on_init: handle_init,
    on_message: handle_named_message,
  )
}

fn handle_init(
  subject: Subject(TickMessage),
  deps: Dependencies,
) -> #(State, Option(Selector(TickMessage))) {
  send(subject, Tick)
  #(State(count: deps.counter_start, self: subject), None)
}

fn handle_message(
  state: State,
  _message: TickMessage,
  connection: SSEConnection,
  _deps: Dependencies,
) -> Action(State, TickMessage) {
  let ev = event("{\"count\": " <> to_string(state.count) <> "}")
  let _ = handle_event(connection, ev)

  send_after(state.self, 100, Tick)
  create_continuation(State(..state, count: state.count + 1))
}

fn handle_named_message(
  state: State,
  _message: TickMessage,
  connection: SSEConnection,
  _deps: Dependencies,
) -> Action(State, TickMessage) {
  let ev =
    event("{\"count\": " <> to_string(state.count) <> "}")
    |> set_event_name("tick")
    |> set_event_id(to_string(state.count))

  let _ = handle_event(connection, ev)

  send_after(state.self, 100, Tick)
  create_continuation(State(..state, count: state.count + 1))
}
