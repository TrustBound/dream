//// Routes for the SSE tests. GET /events upgrades to SSE, and the stream gets
//// its one message from a selector rather than from the actor's own subject.

import dream/http/request.{type Request, Get}
import dream/http/response.{type Response}
import dream/router.{route, router}
import dream/servers/mist/sse
import gleam/erlang/process.{type Selector, type Subject}
import gleam/option.{type Option, Some}

pub fn selector_events_router() {
  router()
  |> route(
    method: Get,
    path: "/events",
    controller: selector_events_controller,
    middleware: [],
  )
}

pub type SelectorDeps {
  SelectorDeps
}

fn selector_events_controller(
  request: Request,
  _context,
  _services,
) -> Response {
  sse.upgrade_to_sse(
    request,
    dependencies: SelectorDeps,
    on_init: init_with_selector,
    on_message: send_message_as_event,
  )
}

// Sends nothing to the actor's own subject. The only message goes to a
// separate subject that only the returned selector receives from.
fn init_with_selector(
  _subject: Subject(String),
  _deps: SelectorDeps,
) -> #(Nil, Option(Selector(String))) {
  let side_subject = process.new_subject()
  process.send(side_subject, "from-selector")
  let selector = process.new_selector() |> process.select(side_subject)
  #(Nil, Some(selector))
}

fn send_message_as_event(
  state: Nil,
  message: String,
  connection: sse.SSEConnection,
  _deps: SelectorDeps,
) -> sse.Action(Nil, String) {
  let _ = sse.send_event(connection, sse.event(message))
  sse.continue_connection(state)
}
