//// Streaming guide: Server-Sent Events
////
//// SSE controllers that use `upgrade_to_sse`, as shown in
//// docs/guides/streaming.md.

import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/sse.{
  type Action, type Event, type SSEConnection, create_continuation, event,
  handle_event, stop_connection, upgrade_to_sse,
}
import gleam/erlang/process.{type Selector, type Subject, send}
import gleam/int.{to_string}
import gleam/option.{type Option, None}

pub type Message {
  Tick
}

pub type ProgressMessage {
  ProgressUpdate(percent: Int)
}

pub fn handle_events(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: fn(subject, _dependencies) {
      send(subject, Tick)
      #(0, None)
    },
    on_message: fn(count, _message, connection, _dependencies) {
      let _ = handle_event(connection, event("ping"))
      create_continuation(count + 1)
    },
  )
}

pub fn long_running_task(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: start_progress,
    on_message: send_progress,
  )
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
  let _ = handle_event(connection, progress_to_event(message.percent))
  continue_until_done(subject, message.percent)
}

fn continue_until_done(
  subject: Subject(ProgressMessage),
  percent: Int,
) -> Action(Subject(ProgressMessage), ProgressMessage) {
  case percent >= 100 {
    True -> stop_connection()
    False -> {
      send(subject, ProgressUpdate(percent + 25))
      create_continuation(subject)
    }
  }
}

fn progress_to_event(percent: Int) -> Event {
  event("{\"progress\": " <> to_string(percent) <> "}")
}
