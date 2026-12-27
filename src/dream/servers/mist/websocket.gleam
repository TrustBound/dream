//// WebSocket support for Dream (Mist server adapter)
////
//// Guide: [Build a chat with WebSockets](https://hexdocs.pm/dream/3.0.0/guides/websockets.html).
////
//// This module provides Dream's WebSocket abstraction for the Mist server
//// adapter. It upgrades an HTTP request to a WebSocket connection and runs
//// a typed message loop driven by your handler functions.
////
//// Most applications will import this module as:
////
//// ### Import the module <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_websocket_chat.gleam#L6-L9"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// import dream/servers/mist/websocket.{
////   type Action, type Connection, type Message, TextMessage, create_continuation,
////   handle_text_send, start_websocket,
//// }
//// ```
////
//// ## Concepts
////
//// - `Connection` – opaque handle to the WebSocket. Use it to send messages
////   back to the client.
//// - `Message(custom)` – messages received from the client or from your
////   application via a `Selector(custom)` (text, binary, custom).
////   A close is not a message: `on_close` runs for it.
//// - `Action(state, custom)` – the next step in the WebSocket state machine,
////   returned from your `on_message` handler.
////
//// The typical lifecycle is:
////
//// 1. Router sends a request to a controller.
//// 2. Controller calls `start_websocket`.
//// 3. `on_init` runs once when the WebSocket is established.
//// 4. `on_message` runs for each incoming or custom message.
//// 5. `on_close` runs after the connection closes.
////
//// Handlers follow Dream's "no closures" rule: instead of capturing
//// dependencies, you define a `Dependencies` type and pass it explicitly
//// into `start_websocket` so every handler receives what it needs.
////
//// ## Example (echo chat)
////
//// ### Echo chat <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_websocket_chat.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// //// Doc comment example: dream/servers/mist/websocket, module "Example (echo
//// //// chat)".
////
//// import dream/http/request.{type Request, get_query_param}
//// import dream/http/response.{type Response}
//// import dream/servers/mist/websocket.{
////   type Action, type Connection, type Message, TextMessage, create_continuation,
////   handle_text_send, start_websocket,
//// }
//// import gleam/erlang/process.{type Selector}
//// import gleam/option.{type Option, None, unwrap}
////
//// pub type Dependencies {
////   Dependencies(user_name: String)
//// }
////
//// pub fn handle_upgrade(request: Request, _context, _services) -> Response {
////   let user = get_query_param(request.query, "user")
////   let user = unwrap(user, "Anonymous")
////   let dependencies = Dependencies(user_name: user)
////
////   start_websocket(
////     request,
////     dependencies: dependencies,
////     on_init: handle_init,
////     on_message: handle_message,
////     on_close: handle_close,
////   )
//// }
////
//// fn handle_init(
////   _dependencies: Dependencies,
////   _connection: Connection,
//// ) -> #(String, Option(Selector(String))) {
////   // Initial state is an empty string, no extra messages yet
////   #("", None)
//// }
////
//// fn handle_message(
////   state: String,
////   message: Message(String),
////   dependencies: Dependencies,
////   connection: Connection,
//// ) -> Action(String, String) {
////   case message {
////     TextMessage(text) -> {
////       let reply = dependencies.user_name <> ": " <> text
////       let _ = handle_text_send(reply, connection)
////       create_continuation(state)
////     }
////     _ -> create_continuation(state)
////   }
//// }
////
//// fn handle_close(_state: String, _dependencies: Dependencies) -> Nil {
////   Nil
//// }
//// ```

import dream/http/request.{type Request}
import dream/http/response.{
  type Response, Response, Upgrade, create_empty_response,
}
import gleam/erlang/process.{type Selector}
import gleam/http/request as http_request
import gleam/http/response as http_response
import gleam/option.{type Option}
import gleam/result.{map_error}
import glisten/socket.{type SocketReason}
import mist.{
  type Next, type ResponseData, type WebsocketConnection, type WebsocketMessage,
  Binary, Custom, Text, continue, send_binary_frame, send_text_frame, stop,
  websocket, with_selector,
}

/// A WebSocket connection.
///
/// This is an opaque type that wraps the underlying server's connection.
pub opaque type Connection {
  Connection(internal: WebsocketConnection)
}

/// Messages that can be received over a WebSocket connection.
///
/// A close is not a message: when the connection closes, `on_close` runs.
pub type Message(custom) {
  /// A text frame received from the client
  TextMessage(String)
  /// A binary frame received from the client
  BinaryMessage(BitArray)
  /// A custom message from the application (via selector)
  CustomMessage(custom)
}

/// Errors that can occur when sending WebSocket messages.
pub type SendError {
  /// The transport rejected a frame. Inspect the original socket reason.
  SendFailed(reason: SocketReason)
}

/// The next action to take in the WebSocket loop.
pub opaque type Action(state, custom) {
  Action(internal: Next(state, custom))
}

/// Upgrade an HTTP request to a WebSocket connection.
///
/// This function must be called from within a Dream controller. It handles
/// the protocol upgrade and sets up the WebSocket message loop.
///
/// ## Parameters
///
/// * `request` - The incoming HTTP request
/// * `dependencies` - Application dependencies (services, context, etc.) passed to all handlers
/// * `on_init` - Called when the WebSocket connects. Returns initial state and optional selector.
/// * `on_message` - Called for each WebSocket message. Returns the next action.
/// * `on_close` - Called when the connection closes.
///
/// ## Example
///
/// ### Upgrade to a WebSocket <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_websocket_upgrade.gleam#L9-L34"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn connect(request, _context, services) {
///   start_websocket(
///     request,
///     dependencies: services,
///     on_init: init_handler,
///     on_message: message_handler,
///     on_close: close_handler,
///   )
/// }
///
/// fn init_handler(_services, _connection) {
///   #(0, None)
/// }
///
/// fn message_handler(state, message, _services, connection) {
///   case message {
///     TextMessage(text) -> handle_text(text, state, connection)
///     CustomMessage(custom_message) ->
///       handle_custom(custom_message, state, connection)
///     _ -> create_continuation(state)
///   }
/// }
///
/// fn close_handler(_state, _services) {
///   Nil
/// }
/// ```
///
/// Guide: [Build a chat with WebSockets](https://hexdocs.pm/dream/3.0.0/guides/websockets.html).
pub fn start_websocket(
  request _request: Request,
  dependencies dependencies: deps,
  on_init on_init: fn(deps, Connection) -> #(state, Option(Selector(custom))),
  on_message on_message: fn(state, Message(custom), deps, Connection) ->
    Action(state, custom),
  on_close on_close: fn(state, deps) -> Nil,
) -> Response {
  // Defer the switch until middleware has returned the final response.
  Response(
    ..create_empty_response(200),
    body: Upgrade(fn(transport, _headers) {
      start_socket(transport, dependencies, on_init, on_message, on_close)
    }),
  )
}

/// Continue the WebSocket loop with the current state.
///
/// ## Example
///
/// ### Keep the socket open <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_websocket_upgrade.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Doc comment example: dream/servers/mist/websocket.upgrade_websocket
///
/// import dream/servers/mist/websocket.{
///   CustomMessage, TextMessage, create_continuation, handle_text_send,
///   start_websocket,
/// }
/// import gleam/option.{None}
///
/// pub fn connect(request, _context, services) {
///   start_websocket(
///     request,
///     dependencies: services,
///     on_init: init_handler,
///     on_message: message_handler,
///     on_close: close_handler,
///   )
/// }
///
/// fn init_handler(_services, _connection) {
///   #(0, None)
/// }
///
/// fn message_handler(state, message, _services, connection) {
///   case message {
///     TextMessage(text) -> handle_text(text, state, connection)
///     CustomMessage(custom_message) ->
///       handle_custom(custom_message, state, connection)
///     _ -> create_continuation(state)
///   }
/// }
///
/// fn close_handler(_state, _services) {
///   Nil
/// }
///
/// fn handle_text(text, state, connection) {
///   // Handle text message
///   let _ = handle_text_send(text, connection)
///   create_continuation(state + 1)
/// }
///
/// fn handle_custom(custom_message, state, connection) {
///   // Handle custom message from selector
///   let _ = handle_text_send(custom_message, connection)
///   create_continuation(state)
/// }
/// ```
pub fn create_continuation(state: state) -> Action(state, custom) {
  Action(internal: continue(state))
}

/// Continue the WebSocket loop with a selector for receiving custom messages.
///
/// ## Example
///
/// ### Listen to a new subject <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_websocket_selector.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `websocket.continue_connection_with_selector`.
///
/// import dream/errors.{send_error_to_error}
/// import dream/http/request.{type Request}
/// import dream/http/response.{type Response}
/// import dream/servers/mist/websocket.{
///   type Action, type Connection, type Message, CustomMessage, TextMessage,
///   create_continuation, create_continuation_with_selector, handle_text_send,
///   start_websocket, stop_connection,
/// }
/// import dream_errors.{get_message}
/// import gleam/erlang/process.{
///   type Selector, new_selector, new_subject, select, send,
/// }
/// import gleam/io.{println_error}
/// import gleam/option.{type Option, None}
///
/// pub fn notifications(request: Request, _context, _services) -> Response {
///   start_websocket(
///     request,
///     dependencies: Nil,
///     on_init: start,
///     on_message: handle_message,
///     on_close: close,
///   )
/// }
///
/// fn start(
///   _dependencies: Nil,
///   _connection: Connection,
/// ) -> #(Nil, Option(Selector(String))) {
///   #(Nil, None)
/// }
///
/// fn handle_message(
///   state: Nil,
///   message: Message(String),
///   _dependencies: Nil,
///   connection: Connection,
/// ) -> Action(Nil, String) {
///   case message {
///     TextMessage("subscribe") -> subscribe(state)
///     CustomMessage(text) -> forward(state, text, connection)
///     _ -> create_continuation(state)
///   }
/// }
///
/// fn subscribe(state: Nil) -> Action(Nil, String) {
///   let notifications = new_subject()
///   send(notifications, "You are subscribed")
///   // From now on the loop also receives the messages sent to notifications
///   let selector =
///     new_selector()
///     |> select(notifications)
///   create_continuation_with_selector(state, selector)
/// }
///
/// fn forward(
///   state: Nil,
///   text: String,
///   connection: Connection,
/// ) -> Action(Nil, String) {
///   case handle_text_send(text, connection) {
///     Ok(Nil) -> create_continuation(state)
///     Error(reason) -> {
///       println_error(get_message(send_error_to_error(reason)))
///       stop_connection()
///     }
///   }
/// }
///
/// fn close(_state: Nil, _dependencies: Nil) -> Nil {
///   Nil
/// }
/// ```
pub fn create_continuation_with_selector(
  state: state,
  selector: Selector(custom),
) -> Action(state, custom) {
  Action(internal: continue(state) |> with_selector(selector))
}

/// Stop the WebSocket loop normally.
///
/// ## Example
///
/// ### Close the socket <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_websocket_stop.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `websocket.stop_connection`.
///
/// import dream/http/request.{type Request}
/// import dream/http/response.{type Response}
/// import dream/servers/mist/websocket.{
///   type Action, type Connection, type Message, TextMessage, create_continuation,
///   start_websocket, stop_connection,
/// }
/// import gleam/erlang/process.{type Selector}
/// import gleam/option.{type Option, None}
///
/// pub fn conversation(request: Request, _context, _services) -> Response {
///   start_websocket(
///     request,
///     dependencies: Nil,
///     on_init: start,
///     on_message: handle_message,
///     on_close: close,
///   )
/// }
///
/// fn start(
///   _dependencies: Nil,
///   _connection: Connection,
/// ) -> #(Nil, Option(Selector(Nil))) {
///   #(Nil, None)
/// }
///
/// fn handle_message(
///   state: Nil,
///   message: Message(Nil),
///   _dependencies: Nil,
///   _connection: Connection,
/// ) -> Action(Nil, Nil) {
///   case message {
///     // The client sent "bye": stop the loop, and the server closes the socket
///     TextMessage("bye") -> stop_connection()
///     _ -> create_continuation(state)
///   }
/// }
///
/// fn close(_state: Nil, _dependencies: Nil) -> Nil {
///   Nil
/// }
/// ```
pub fn stop_connection() -> Action(state, custom) {
  Action(internal: stop())
}

/// Send a text frame to the client.
///
/// ## Example
///
/// ### Send text <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_websocket_send.gleam#L15-L23"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn send_greeting(state: Nil, connection: Connection) -> Action(Nil, Nil) {
///   case handle_text_send("Hello!", connection) {
///     Ok(Nil) -> create_continuation(state)
///     Error(reason) -> {
///       println_error(get_message(send_error_to_error(reason)))
///       stop_connection()
///     }
///   }
/// }
/// ```
pub fn handle_text_send(
  message: String,
  connection: Connection,
) -> Result(Nil, SendError) {
  let Connection(internal: mist_connection) = connection
  send_text_frame(mist_connection, message)
  |> map_error(SendFailed)
}

/// Send a binary frame to the client.
///
/// ## Example
///
/// ### Send binary data <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_websocket_send.gleam#L25-L37"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn send_data(
///   state: Nil,
///   data: BitArray,
///   connection: Connection,
/// ) -> Action(Nil, Nil) {
///   case handle_binary_send(data, connection) {
///     Ok(Nil) -> create_continuation(state)
///     Error(reason) -> {
///       println_error(get_message(send_error_to_error(reason)))
///       stop_connection()
///     }
///   }
/// }
/// ```
pub fn handle_binary_send(
  message: BitArray,
  connection: Connection,
) -> Result(Nil, SendError) {
  let Connection(internal: mist_connection) = connection
  send_binary_frame(mist_connection, message)
  |> map_error(SendFailed)
}

fn start_socket(
  transport: http_request.Request(mist.Connection),
  dependencies: deps,
  on_init: fn(deps, Connection) -> #(state, Option(Selector(custom))),
  on_message: fn(state, Message(custom), deps, Connection) ->
    Action(state, custom),
  on_close: fn(state, deps) -> Nil,
) -> http_response.Response(ResponseData) {
  websocket(
    request: transport,
    on_init: fn(connection) { on_init(dependencies, Connection(connection)) },
    handler: fn(state, message, connection) {
      handle_socket_message(
        state,
        message,
        connection,
        dependencies,
        on_message,
      )
    },
    on_close: fn(state) { on_close(state, dependencies) },
  )
}

fn handle_socket_message(
  state: state,
  message: WebsocketMessage(custom),
  connection: WebsocketConnection,
  dependencies: deps,
  on_message: fn(state, Message(custom), deps, Connection) ->
    Action(state, custom),
) -> Next(state, custom) {
  let Action(next) =
    on_message(
      state,
      convert_mist_message_to_dream(message),
      dependencies,
      Connection(connection),
    )
  next
}

// ============================================================================
// Internal Conversion
// ============================================================================

fn convert_mist_message_to_dream(
  mist_message: WebsocketMessage(custom),
) -> Message(custom) {
  case mist_message {
    Text(text) -> TextMessage(text)
    Binary(data) -> BinaryMessage(data)
    Custom(custom) -> CustomMessage(custom)
  }
}
