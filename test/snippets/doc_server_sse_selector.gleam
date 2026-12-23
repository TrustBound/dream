//// Example for the doc of `sse.continue_connection_with_selector`.

import dream/http/request.{type Request}
import dream/http/response.{type Response}
import dream/servers/mist/sse.{
  type Action, type SSEConnection, EventWriteFailed, create_continuation,
  create_continuation_with_selector, event, handle_event, stop_connection,
  upgrade_to_sse,
}
import gleam/erlang/process.{
  type Selector, type Subject, new_selector, new_subject, select_map, send,
}
import gleam/option.{type Option, None}

pub type Message {
  Start
  Greeting(String)
}

pub fn greetings(request: Request, _context, _services) -> Response {
  upgrade_to_sse(
    request,
    dependencies: Nil,
    on_init: start,
    on_message: handle_message,
  )
}

fn start(
  subject: Subject(Message),
  _dependencies: Nil,
) -> #(Nil, Option(Selector(Message))) {
  send(subject, Start)
  #(Nil, None)
}

fn handle_message(
  state: Nil,
  message: Message,
  connection: SSEConnection,
  _dependencies: Nil,
) -> Action(Nil, Message) {
  case message {
    Start -> listen_for_greetings(state)
    Greeting(text) -> send_greeting(state, connection, text)
  }
}

fn listen_for_greetings(state: Nil) -> Action(Nil, Message) {
  let greetings = new_subject()
  send(greetings, "hello")
  // From now on the actor receives the messages sent to greetings
  let selector =
    new_selector()
    |> select_map(greetings, Greeting)
  create_continuation_with_selector(state, selector)
}

fn send_greeting(
  state: Nil,
  connection: SSEConnection,
  text: String,
) -> Action(Nil, Message) {
  case handle_event(connection, event(text)) {
    Ok(Nil) -> create_continuation(state)
    Error(EventWriteFailed) -> stop_connection()
  }
}
