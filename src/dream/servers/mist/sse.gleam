//// Server-Sent Events support for Dream (Mist server adapter)
////
//// Guide: [Push live updates with server-sent events](https://hexdocs.pm/dream/3.0.0/guides/sse.html).
////
//// This module provides Dream's SSE abstraction for the Mist server adapter.
//// It upgrades an HTTP request to an SSE connection backed by a dedicated OTP
//// actor with its own mailbox, avoiding the stalling issues of chunked
//// transfer encoding.
////
//// Most applications will import this module as:
////
//// ### Import the module <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_ticker.gleam#L5-L8"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// import dream/servers/mist/sse.{
////   type Action, type SSEConnection, EventWriteFailed, create_continuation,
////   handle_event, set_event_id, set_event_name, stop_connection, upgrade_to_sse,
//// }
//// ```
////
//// ## Concepts
////
//// - `SSEConnection` – opaque handle to the SSE connection. Pass it to
////   `handle_event` to write events to the client.
//// - `Event` – a structured SSE event with data, optional name, id, and retry.
////   Built with the `event`, `set_event_name`, `set_event_id`, and `set_event_retry`
////   functions.
//// - `Action(state, message)` – the next step in the SSE state machine,
////   returned from your `on_message` handler.
////
//// The typical lifecycle is:
////
//// 1. Router sends a request to a controller.
//// 2. Controller calls `upgrade_to_sse`.
//// 3. Middleware runs on the dummy response (adding CORS, security headers, etc.).
//// 4. The handler performs the actual Mist SSE upgrade, forwarding all
////    middleware-applied headers to the client.
//// 5. `on_init` runs once, receiving a `Subject(message)` that external
////    code can use to send messages into the actor.
//// 6. `on_message` runs for each message received by the actor.
////
//// Handlers follow Dream's "no closures" rule: instead of capturing
//// dependencies, you define a `Dependencies` type and pass it explicitly
//// into `upgrade_to_sse` so every handler receives what it needs.
////
//// ## Example (ticker)
////
//// ### Send a tick every second <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_ticker.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// //// Doc comment example: dream/servers/mist/sse, module "Example (ticker)".
////
//// import dream/http/request.{type Request}
//// import dream/http/response.{type Response}
//// import dream/servers/mist/sse.{
////   type Action, type SSEConnection, EventWriteFailed, create_continuation,
////   handle_event, set_event_id, set_event_name, stop_connection, upgrade_to_sse,
//// }
//// import gleam/erlang/process.{type Selector, type Subject, send, send_after}
//// import gleam/int.{to_string}
//// import gleam/option.{type Option, None}
////
//// pub type Dependencies {
////   Dependencies
//// }
////
//// pub type Tick {
////   Tick
//// }
////
//// pub type Ticker {
////   Ticker(subject: Subject(Tick), count: Int)
//// }
////
//// pub fn handle_events(request: Request, _context, _services) -> Response {
////   upgrade_to_sse(
////     request,
////     dependencies: Dependencies,
////     on_init: handle_init,
////     on_message: handle_message,
////   )
//// }
////
//// fn handle_init(
////   subject: Subject(Tick),
////   _dependencies: Dependencies,
//// ) -> #(Ticker, Option(Selector(Tick))) {
////   send(subject, Tick)
////   #(Ticker(subject:, count: 0), None)
//// }
////
//// fn handle_message(
////   ticker: Ticker,
////   _message: Tick,
////   connection: SSEConnection,
////   _dependencies: Dependencies,
//// ) -> Action(Ticker, Tick) {
////   let count = to_string(ticker.count)
////   let event =
////     sse.event(count)
////     |> set_event_name("tick")
////     |> set_event_id(count)
////   case handle_event(connection, event) {
////     Ok(Nil) -> {
////       // The actor receives messages sent to its subject, and messages
////       // from the selector that on_init returns
////       send_after(ticker.subject, 1000, Tick)
////       create_continuation(Ticker(..ticker, count: ticker.count + 1))
////     }
////     Error(EventWriteFailed) -> stop_connection()
////   }
//// }
//// ```

import dream/http/request.{type Request}
import dream/http/response.{
  type Response, Response, Upgrade, create_empty_response,
}
import gleam/erlang/process.{type Selector, type Subject}
import gleam/http/request as http_request
import gleam/http/response.{new, set_header} as http_response
import gleam/list.{fold}
import gleam/option.{type Option}
import gleam/otp/actor.{type Next, continue, stop, with_selector}
import gleam/result.{replace_error}
import gleam/string_tree.{from_string}
import mist.{
  type Connection, type ResponseData, type SSEConnection as MistSSEConnection,
  type SSEEvent, event_id, event_name, event_retry, send_event,
  server_sent_events_with_selector,
}

/// An SSE connection handle.
///
/// This is an opaque type that wraps the underlying server's SSE connection.
/// Pass it to `handle_event` to write events to the client.
pub opaque type SSEConnection {
  SSEConnection(internal: MistSSEConnection)
}

/// A structured SSE event.
///
/// Build events with `event`, then optionally add a name, id, or retry
/// interval using the `set_event_name`, `set_event_id`, and `set_event_retry` functions.
///
/// ## Example
///
/// ### Build an event <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_events.gleam#L7-L12"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn greeting_event() -> Event {
///   sse.event("hello world")
///   |> set_event_name("greeting")
///   |> set_event_id("1")
///   |> set_event_retry(5000)
/// }
/// ```
pub opaque type Event {
  Event(internal: SSEEvent)
}

/// The next action to take in the SSE message loop.
pub opaque type Action(state, message) {
  Action(internal: Next(state, message))
}

/// An event could not be delivered to the client.
pub type EventError {
  /// The transport reported a failed write without a further reason.
  EventWriteFailed
}

/// Upgrade an HTTP request to a Server-Sent Events connection.
///
/// This function must be called from within a Dream controller. It defers
/// the actual Mist SSE upgrade until after middleware has run, so any
/// headers added by middleware (CORS, security, etc.) are included in the
/// SSE response sent to the client.
///
/// ## Parameters
///
/// * `request` - The incoming HTTP request
/// * `dependencies` - Application dependencies passed to all handlers
/// * `on_init` - Called once when the actor starts. Receives a
///   `Subject(message)` that external code can send messages to.
///   Returns initial state and an optional selector. The actor always
///   receives messages sent to the subject. If `on_init` returns
///   `Some(selector)`, the actor also receives the messages that the
///   selector selects, for example events from a broadcaster channel.
/// * `on_message` - Called for each message the actor receives.
///   Returns the next action.
///
/// ## Example
///
/// ### Upgrade to SSE <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_upgrade.gleam#L9-L30"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub type Tick {
///   Tick
/// }
///
/// pub fn events(request, _context, services) {
///   upgrade_to_sse(
///     request,
///     dependencies: services,
///     on_init: init_handler,
///     on_message: message_handler,
///   )
/// }
///
/// fn init_handler(subject, _services) {
///   send(subject, Tick)
///   #(0, None)
/// }
///
/// fn message_handler(state, _message, connection, _services) {
///   let _ = handle_event(connection, event("ping"))
///   create_continuation(state + 1)
/// }
/// ```
///
/// Guide: [Push live updates with server-sent events](https://hexdocs.pm/dream/3.0.0/guides/sse.html).
pub fn upgrade_to_sse(
  request _request: Request,
  dependencies dependencies: deps,
  on_init on_init: fn(Subject(message), deps) ->
    #(state, Option(Selector(message))),
  on_message on_message: fn(state, message, SSEConnection, deps) ->
    Action(state, message),
) -> Response {
  Response(
    ..create_empty_response(200),
    body: Upgrade(fn(transport, headers) {
      start_events(transport, headers, dependencies, on_init, on_message)
    }),
  )
}

/// Send an SSE event to the client.
///
/// ## Example
///
/// ### Stop when the client is gone <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_send.gleam#L23-L33"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn handle_message(
///   state: Int,
///   _message: Greet,
///   connection: SSEConnection,
///   _dependencies: Nil,
/// ) -> Action(Int, Greet) {
///   case handle_event(connection, event("hello")) {
///     Ok(Nil) -> create_continuation(state)
///     Error(EventWriteFailed) -> stop_connection()
///   }
/// }
/// ```
pub fn handle_event(
  connection: SSEConnection,
  event: Event,
) -> Result(Nil, EventError) {
  let SSEConnection(internal: mist_connection) = connection
  let Event(internal: mist_event) = event
  send_event(mist_connection, mist_event)
  |> replace_error(EventWriteFailed)
}

/// Create an SSE event with the given data string.
///
/// The data is the only required field. Use `set_event_name`, `set_event_id`, and
/// `set_event_retry` to add optional fields.
///
/// ## Example
///
/// ### Create an event <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_events.gleam#L14-L17"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn count_event() -> Event {
///   let event = sse.event("{\"count\": 42}")
///   event
/// }
/// ```
pub fn event(data: String) -> Event {
  Event(internal: mist.event(from_string(data)))
}

/// Set the event type name.
///
/// Clients can filter on this with `EventSource.addEventListener("name", ...)`.
///
/// ## Example
///
/// ### Name an event <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_events.gleam#L19-L22"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn named_event() -> Event {
///   sse.event("payload")
///   |> set_event_name("tick")
/// }
/// ```
pub fn set_event_name(event: Event, name: String) -> Event {
  let Event(internal: mist_event) = event
  Event(internal: event_name(mist_event, name))
}

/// Set the event ID.
///
/// The client sends this as `Last-Event-ID` when reconnecting, allowing
/// the server to resume from where it left off.
///
/// ## Example
///
/// ### Give an event an ID <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_events.gleam#L24-L27"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn numbered_event() -> Event {
///   sse.event("payload")
///   |> set_event_id("42")
/// }
/// ```
pub fn set_event_id(event: Event, id: String) -> Event {
  let Event(internal: mist_event) = event
  Event(internal: event_id(mist_event, id))
}

/// Set the retry interval in milliseconds.
///
/// This tells the client how long to wait before attempting to reconnect
/// after a connection loss.
///
/// ## Example
///
/// ### Set the retry time <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_events.gleam#L29-L32"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn retry_event() -> Event {
///   sse.event("payload")
///   |> set_event_retry(5000)
/// }
/// ```
pub fn set_event_retry(event: Event, retry_ms: Int) -> Event {
  let Event(internal: mist_event) = event
  Event(internal: event_retry(mist_event, retry_ms))
}

/// Continue the SSE message loop with the given state.
///
/// ## Example
///
/// ### Keep the stream open <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_upgrade.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Doc comment example: dream/servers/mist/sse.upgrade_to_sse
///
/// import dream/servers/mist/sse.{
///   create_continuation, event, handle_event, upgrade_to_sse,
/// }
/// import gleam/erlang/process.{send}
/// import gleam/option.{None}
///
/// pub type Tick {
///   Tick
/// }
///
/// pub fn events(request, _context, services) {
///   upgrade_to_sse(
///     request,
///     dependencies: services,
///     on_init: init_handler,
///     on_message: message_handler,
///   )
/// }
///
/// fn init_handler(subject, _services) {
///   send(subject, Tick)
///   #(0, None)
/// }
///
/// fn message_handler(state, _message, connection, _services) {
///   let _ = handle_event(connection, event("ping"))
///   create_continuation(state + 1)
/// }
/// ```
pub fn create_continuation(state: state) -> Action(state, message) {
  Action(internal: continue(state))
}

/// Continue the SSE message loop with a new selector.
///
/// Use this to change which messages the actor listens for after
/// handling a message. The new selector replaces the current one,
/// including the actor's own subject. If the actor must still receive
/// messages sent to its subject, select the subject in the new selector.
///
/// ## Example
///
/// ### Listen to a new subject <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_selector.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `sse.continue_connection_with_selector`.
///
/// import dream/http/request.{type Request}
/// import dream/http/response.{type Response}
/// import dream/servers/mist/sse.{
///   type Action, type SSEConnection, EventWriteFailed, create_continuation,
///   create_continuation_with_selector, event, handle_event, stop_connection,
///   upgrade_to_sse,
/// }
/// import gleam/erlang/process.{
///   type Selector, type Subject, new_selector, new_subject, select_map, send,
/// }
/// import gleam/option.{type Option, None}
///
/// pub type Message {
///   Start
///   Greeting(String)
/// }
///
/// pub fn greetings(request: Request, _context, _services) -> Response {
///   upgrade_to_sse(
///     request,
///     dependencies: Nil,
///     on_init: start,
///     on_message: handle_message,
///   )
/// }
///
/// fn start(
///   subject: Subject(Message),
///   _dependencies: Nil,
/// ) -> #(Nil, Option(Selector(Message))) {
///   send(subject, Start)
///   #(Nil, None)
/// }
///
/// fn handle_message(
///   state: Nil,
///   message: Message,
///   connection: SSEConnection,
///   _dependencies: Nil,
/// ) -> Action(Nil, Message) {
///   case message {
///     Start -> listen_for_greetings(state)
///     Greeting(text) -> send_greeting(state, connection, text)
///   }
/// }
///
/// fn listen_for_greetings(state: Nil) -> Action(Nil, Message) {
///   let greetings = new_subject()
///   send(greetings, "hello")
///   // From now on the actor receives the messages sent to greetings
///   let selector =
///     new_selector()
///     |> select_map(greetings, Greeting)
///   create_continuation_with_selector(state, selector)
/// }
///
/// fn send_greeting(
///   state: Nil,
///   connection: SSEConnection,
///   text: String,
/// ) -> Action(Nil, Message) {
///   case handle_event(connection, event(text)) {
///     Ok(Nil) -> create_continuation(state)
///     Error(EventWriteFailed) -> stop_connection()
///   }
/// }
/// ```
pub fn create_continuation_with_selector(
  state: state,
  selector: Selector(message),
) -> Action(state, message) {
  Action(internal: continue(state) |> with_selector(selector))
}

/// Stop the SSE message loop normally.
///
/// The actor will shut down and the mist handler will detect the process
/// exit via its monitor.
///
/// ## Example
///
/// ### Stop the stream <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_sse_stop.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `sse.stop_connection`.
///
/// import dream/http/request.{type Request}
/// import dream/http/response.{type Response}
/// import dream/servers/mist/sse.{
///   type Action, type SSEConnection, EventWriteFailed, create_continuation, event,
///   handle_event, stop_connection, upgrade_to_sse,
/// }
/// import gleam/erlang/process.{type Selector, type Subject, send}
/// import gleam/int.{to_string}
/// import gleam/option.{type Option, None}
///
/// pub type Tick {
///   Tick
/// }
///
/// pub type Countdown {
///   Countdown(subject: Subject(Tick), count: Int)
/// }
///
/// pub fn countdown(request: Request, _context, _services) -> Response {
///   upgrade_to_sse(
///     request,
///     dependencies: Nil,
///     on_init: start_countdown,
///     on_message: count_down,
///   )
/// }
///
/// fn start_countdown(
///   subject: Subject(Tick),
///   _dependencies: Nil,
/// ) -> #(Countdown, Option(Selector(Tick))) {
///   send(subject, Tick)
///   #(Countdown(subject: subject, count: 3), None)
/// }
///
/// fn count_down(
///   countdown: Countdown,
///   _message: Tick,
///   connection: SSEConnection,
///   _dependencies: Nil,
/// ) -> Action(Countdown, Tick) {
///   case countdown.count {
///     // Stop after "1": the actor ends and the server closes the stream
///     0 -> stop_connection()
///     _ -> send_count(countdown, connection)
///   }
/// }
///
/// fn send_count(
///   countdown: Countdown,
///   connection: SSEConnection,
/// ) -> Action(Countdown, Tick) {
///   case handle_event(connection, event(to_string(countdown.count))) {
///     Ok(Nil) -> {
///       send(countdown.subject, Tick)
///       create_continuation(Countdown(..countdown, count: countdown.count - 1))
///     }
///     Error(EventWriteFailed) -> stop_connection()
///   }
/// }
/// ```
pub fn stop_connection() -> Action(state, message) {
  Action(internal: stop())
}

fn start_events(
  transport: http_request.Request(Connection),
  headers: List(#(String, String)),
  dependencies: deps,
  on_init: fn(Subject(message), deps) -> #(state, Option(Selector(message))),
  on_message: fn(state, message, SSEConnection, deps) -> Action(state, message),
) -> http_response.Response(ResponseData) {
  let initial_response =
    fold(headers, new(200), fn(response, header) {
      set_header(response, header.0, header.1)
    })
  server_sent_events_with_selector(
    request: transport,
    initial_response: initial_response,
    init: fn(subject) { on_init(subject, dependencies) },
    loop: fn(state, message, connection) {
      handle_event_message(state, message, connection, dependencies, on_message)
    },
  )
}

fn handle_event_message(
  state: state,
  message: message,
  connection: MistSSEConnection,
  dependencies: deps,
  on_message: fn(state, message, SSEConnection, deps) -> Action(state, message),
) -> Next(state, message) {
  let Action(next) =
    on_message(state, message, SSEConnection(connection), dependencies)
  next
}
