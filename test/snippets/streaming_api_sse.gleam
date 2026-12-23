//// Streaming API reference: Server-Sent Events
////
//// A controller that upgrades to SSE and sends two named events. The actor
//// stops when an event cannot be sent because the client has gone.

import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/sse.{
  type Action, type Event, type SSEConnection, EventWriteFailed,
  create_continuation, event, handle_event, set_event_id, set_event_name,
  set_event_retry, stop_connection, upgrade_to_sse,
}
import gleam/erlang/process.{send}
import gleam/int.{to_string}
import gleam/option.{None}

pub type Message {
  Tick
}

pub fn handle_events(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: fn(subject, _dependencies) {
      send(subject, Tick)
      send(subject, Tick)
      #(0, None)
    },
    on_message: fn(count, _message, connection, _dependencies) {
      send_tick(connection, count)
    },
  )
}

pub fn create_tick_event(count: Int) -> Event {
  let count_text = to_string(count)
  event("{\"count\": " <> count_text <> "}")
  |> set_event_name("tick")
  |> set_event_id(count_text)
  |> set_event_retry(5000)
}

fn send_tick(connection: SSEConnection, count: Int) -> Action(Int, Message) {
  case handle_event(connection, create_tick_event(count)) {
    Ok(Nil) -> create_continuation(count + 1)
    Error(EventWriteFailed) -> stop_connection()
  }
}
