//// SSE guide: event builders
////
//// Builds SSE events and sends them, as shown in docs/guides/sse.md.

import dream/servers/mist/sse.{
  type Action, type Event, type SSEConnection, EventWriteFailed,
  create_continuation, handle_event, set_event_id, set_event_name,
  set_event_retry, stop_connection,
}

pub fn build_minimal_event() -> Event {
  // Minimal event (data only)
  sse.event("hello world")
}

pub fn build_full_event() -> Event {
  // Event with all optional fields
  sse.event("{\"count\": 42}")
  // event: tick
  |> set_event_name("tick")
  // id: 42
  |> set_event_id("42")
  // retry: 5000
  |> set_event_retry(5000)
}

pub fn send_event_or_stop(
  state: state,
  connection: SSEConnection,
  event: Event,
) -> Action(state, message) {
  case handle_event(connection, event) {
    Ok(Nil) -> create_continuation(state)
    Error(EventWriteFailed) -> stop_connection()
  }
}
