//// SSE Event Builders
////
//// Example snippet showing how to build SSE events with optional
//// name, id, and retry fields.

import dream/servers/mist/sse.{
  type Event, event, set_event_id, set_event_name, set_event_retry,
}

pub fn build_event() -> Result(Event, Nil) {
  let ev =
    event("{\"count\": 1}")
    |> set_event_name("tick")
    |> set_event_id("42")
    |> set_event_retry(5000)

  Ok(ev)
}
