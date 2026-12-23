//// Streaming quick reference: Server-Sent Events
////
//// SSE controllers that use `upgrade_to_sse`, as shown in
//// the Recipes section of docs/reference/streaming-api.md.

import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/sse.{
  type Action, type Event, type SSEConnection, create_continuation, event,
  handle_event, stop_connection, upgrade_to_sse,
}
import gleam/erlang/process.{type Selector, type Subject, send}
import gleam/int.{to_string}
import gleam/list.{each}
import gleam/option.{type Option, None}

pub type Services {
  Services(events: List(String))
}

pub type EventMessage {
  Publish(data: String)
}

pub type ProgressMessage {
  ProgressUpdate(percent: Int)
}

pub fn events(request: Request, _context, services: Services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: services.events,
    on_init: publish_events,
    on_message: send_event,
  )
}

pub fn long_task(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: start_progress,
    on_message: send_progress,
  )
}

fn publish_events(
  subject: Subject(EventMessage),
  events: List(String),
) -> #(Nil, Option(Selector(EventMessage))) {
  each(events, fn(data) { send(subject, Publish(data)) })
  #(Nil, None)
}

fn send_event(
  state: Nil,
  message: EventMessage,
  connection: SSEConnection,
  _events: List(String),
) -> Action(Nil, EventMessage) {
  let _ = handle_event(connection, event(message.data))
  create_continuation(state)
}

fn start_progress(
  subject: Subject(ProgressMessage),
  _dependencies: Nil,
) -> #(Subject(ProgressMessage), Option(Selector(ProgressMessage))) {
  send(subject, ProgressUpdate(0))
  #(subject, None)
}

fn send_progress(
  subject: Subject(ProgressMessage),
  message: ProgressMessage,
  connection: SSEConnection,
  _dependencies: Nil,
) -> Action(Subject(ProgressMessage), ProgressMessage) {
  let _ = handle_event(connection, percent_to_event(message.percent))
  case message.percent >= 100 {
    True -> stop_connection()
    False -> {
      send(subject, ProgressUpdate(message.percent + 25))
      create_continuation(subject)
    }
  }
}

fn percent_to_event(percent: Int) -> Event {
  event("{\"progress\": " <> to_string(percent) <> "}")
}
