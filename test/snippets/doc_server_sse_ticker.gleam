//// Doc comment example: dream/servers/mist/sse, module "Example (ticker)".

import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/sse.{
  type Action, type SSEConnection, EventWriteFailed, create_continuation,
  handle_event, set_event_id, set_event_name, stop_connection, upgrade_to_sse,
}
import gleam/erlang/process.{type Selector, type Subject, send, send_after}
import gleam/int.{to_string}
import gleam/option.{type Option, None}

pub type Dependencies {
  Dependencies
}

pub type Tick {
  Tick
}

pub type Ticker {
  Ticker(subject: Subject(Tick), count: Int)
}

pub fn handle_events(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Dependencies,
    on_init: handle_init,
    on_message: handle_message,
  )
}

fn handle_init(
  subject: Subject(Tick),
  _dependencies: Dependencies,
) -> #(Ticker, Option(Selector(Tick))) {
  send(subject, Tick)
  #(Ticker(subject:, count: 0), None)
}

fn handle_message(
  ticker: Ticker,
  _message: Tick,
  connection: SSEConnection,
  _dependencies: Dependencies,
) -> Action(Ticker, Tick) {
  let count = to_string(ticker.count)
  let event =
    sse.event(count)
    |> set_event_name("tick")
    |> set_event_id(count)
  case handle_event(connection, event) {
    Ok(Nil) -> {
      // The actor receives messages sent to its subject, and messages
      // from the selector that on_init returns
      send_after(ticker.subject, 1000, Tick)
      create_continuation(Ticker(..ticker, count: ticker.count + 1))
    }
    Error(EventWriteFailed) -> stop_connection()
  }
}
