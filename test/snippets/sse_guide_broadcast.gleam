//// SSE guide: broadcasting
////
//// An SSE controller that subscribes to a broadcaster and sends each
//// published event to the client, as shown in docs/guides/sse.md.

import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/sse.{
  type Action, type SSEConnection, EventWriteFailed, create_continuation,
  handle_event, set_event_id, stop_connection, upgrade_to_sse,
}
import dream/services/broadcaster.{
  type Broadcaster, channel_to_selector, subscribe,
}
import gleam/erlang/process.{type Selector, type Subject}
import gleam/int.{to_string}
import gleam/option.{type Option, Some}

pub type AppEvent {
  AppEvent(text: String)
}

pub type Dependencies {
  Dependencies(event_bus: Broadcaster(AppEvent))
}

pub fn handle_events(
  request: Request,
  _context,
  event_bus: Broadcaster(AppEvent),
) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Dependencies(event_bus: event_bus),
    on_init: handle_init,
    on_message: handle_message,
  )
}

pub fn handle_init(
  _subject: Subject(AppEvent),
  dependencies: Dependencies,
) -> #(Int, Option(Selector(AppEvent))) {
  let selector =
    subscribe(dependencies.event_bus)
    |> channel_to_selector
  #(0, Some(selector))
}

fn handle_message(
  count: Int,
  message: AppEvent,
  connection: SSEConnection,
  _dependencies: Dependencies,
) -> Action(Int, AppEvent) {
  let AppEvent(text) = message
  let event =
    sse.event(text)
    |> set_event_id(to_string(count))
  case handle_event(connection, event) {
    Ok(Nil) -> create_continuation(count + 1)
    Error(EventWriteFailed) -> stop_connection()
  }
}
