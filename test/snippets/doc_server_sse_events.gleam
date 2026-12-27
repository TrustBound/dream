//// Doc comment examples: building events with dream/servers/mist/sse

import dream/servers/mist/sse.{
  type Event, set_event_id, set_event_name, set_event_retry,
}

pub fn greeting_event() -> Event {
  sse.event("hello world")
  |> set_event_name("greeting")
  |> set_event_id("1")
  |> set_event_retry(5000)
}

pub fn count_event() -> Event {
  let event = sse.event("{\"count\": 42}")
  event
}

pub fn named_event() -> Event {
  sse.event("payload")
  |> set_event_name("tick")
}

pub fn numbered_event() -> Event {
  sse.event("payload")
  |> set_event_id("42")
}

pub fn retry_event() -> Event {
  sse.event("payload")
  |> set_event_retry(5000)
}
