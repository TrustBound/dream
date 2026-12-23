//// Example for the doc of `sse.stop_connection`.

import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/sse.{
  type Action, type SSEConnection, EventWriteFailed, create_continuation, event,
  handle_event, stop_connection, upgrade_to_sse,
}
import gleam/erlang/process.{type Selector, type Subject, send}
import gleam/int.{to_string}
import gleam/option.{type Option, None}

pub type Tick {
  Tick
}

pub type Countdown {
  Countdown(subject: Subject(Tick), count: Int)
}

pub fn countdown(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: start_countdown,
    on_message: count_down,
  )
}

fn start_countdown(
  subject: Subject(Tick),
  _dependencies: Nil,
) -> #(Countdown, Option(Selector(Tick))) {
  send(subject, Tick)
  #(Countdown(subject: subject, count: 3), None)
}

fn count_down(
  countdown: Countdown,
  _message: Tick,
  connection: SSEConnection,
  _dependencies: Nil,
) -> Action(Countdown, Tick) {
  case countdown.count {
    // Stop after "1": the actor ends and the server closes the stream
    0 -> stop_connection()
    _ -> send_count(countdown, connection)
  }
}

fn send_count(
  countdown: Countdown,
  connection: SSEConnection,
) -> Action(Countdown, Tick) {
  case handle_event(connection, event(to_string(countdown.count))) {
    Ok(Nil) -> {
      send(countdown.subject, Tick)
      create_continuation(Countdown(..countdown, count: countdown.count - 1))
    }
    Error(EventWriteFailed) -> stop_connection()
  }
}
