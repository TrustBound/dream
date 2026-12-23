//// Publish and subscribe for SSE and WebSocket connections
////
//// Guides: [Push live updates with server-sent events](https://hexdocs.pm/dream/3.0.0/guides/sse.html) and [Build a chat with WebSockets](https://hexdocs.pm/dream/3.0.0/guides/websockets.html).

import gleam/erlang/process.{
  type Down, type Monitor, type Pid, type Selector, type Subject,
  demonitor_process, new_selector, new_subject, select, select_map,
  select_monitors, selector_receive, self, send,
}
import gleam/list.{length}
import gleam/otp/actor.{
  type Initialised, type Next, type StartError, type Started, continue,
  initialised, new_with_initialiser, on_message, returning, selecting, start,
}
import gleam/result.{map, replace_error}

/// Publish/subscribe broadcaster for concurrent consumers
///
/// This module implements a small publish/subscribe (pub/sub) service using
/// Gleam/OTP actors. It is a good fit for broadcasting messages to many
/// WebSocket connections, but it can also be used for any fan-out messaging
/// inside your application.
///
/// The flow is:
///
/// 1. Start a `Broadcaster(message)` at application startup and store it in
///    your `Services` type.
/// 2. Each consumer calls `subscribe/1` to obtain a `Channel(message)`.
/// 3. Convert the channel to a `Selector(message)` with `channel_to_selector/1`
///    when you want to receive messages in a select loop (for example inside a
///    WebSocket handler).
/// 4. Call `publish/2` from anywhere in your app to broadcast a message to all
///    current subscribers.
///
/// The broadcaster monitors the process that owns each channel. When that
/// process stops, the broadcaster removes all of its channels, so a consumer
/// that stops without calling `unsubscribe/2` does not stay subscribed.
///
/// For more complex routing, per-room partitioning, or persistence, treat this
/// as a building block and layer additional actor logic on top.
///
/// ## Example
///
/// ### Broadcast chat messages <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_broadcaster.gleam#L3-L54"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/servers/mist/websocket.{
///   type Action, type Connection, type Message, BinaryMessage, CustomMessage,
///   TextMessage, create_continuation, handle_text_send, start_websocket,
/// }
/// import dream/services/broadcaster.{
///   type Broadcaster, channel_to_selector, publish, start_broadcaster, subscribe,
/// }
/// import gleam/erlang/process.{type Selector}
/// import gleam/option.{type Option, Some}
/// import gleam/otp/actor.{type StartError}
/// import gleam/result.{map}
///
/// pub type ChatMessage {
///   ChatMessage(String)
/// }
///
/// // In services.gleam
/// pub type Services {
///   Services(chat_bus: Broadcaster(ChatMessage))
/// }
///
/// pub fn initialize() -> Result(Services, StartError) {
///   use chat_bus <- map(start_broadcaster())
///   Services(chat_bus: chat_bus)
/// }
///
/// // Anywhere in your app
/// pub fn say_hello(services: Services) -> Nil {
///   publish(services.chat_bus, ChatMessage("hello"))
/// }
///
/// /// A WebSocket that says hello to every subscriber when a client sends
/// /// any text, and passes each published message on to its client.
/// pub fn chat(request, _context, services: Services) {
///   start_websocket(
///     request,
///     dependencies: services,
///     on_init: handle_init,
///     on_message: handle_message,
///     on_close: handle_close,
///   )
/// }
///
/// // In WebSocket init handler
/// fn handle_init(
///   services: Services,
///   _connection: Connection,
/// ) -> #(Nil, Option(Selector(ChatMessage))) {
///   let channel = subscribe(services.chat_bus)
///   let selector = channel_to_selector(channel)
///   #(Nil, Some(selector))
/// }
/// ```
pub opaque type Broadcaster(message) {
  Broadcaster(subject: Subject(BroadcasterMessage(message)))
}

/// A channel receives published messages from a broadcaster.
pub opaque type Channel(message) {
  Channel(subject: Subject(message))
}

type BroadcasterMessage(message) {
  /// The channel subject and the process that owns it: the process that
  /// called `subscribe`.
  Subscribe(subject: Subject(message), owner: Pid)
  Unsubscribe(Subject(message))
  Publish(message)
  CountSubscribers(reply_to: Subject(Int))
  /// The monitor of a subscriber whose process went down.
  SubscriberDown(Monitor)
}

/// A subscribed channel subject and the monitor on the process that owns it.
type Subscriber(message) {
  Subscriber(subject: Subject(message), monitor: Monitor)
}

const initialisation_timeout_milliseconds = 1000

const count_timeout_milliseconds = 5000

/// Why the subscriber count could not be read.
pub type CountError {
  /// The broadcaster did not reply before the deadline.
  CountTimeout
}

/// Start a new broadcaster service.
///
/// Returns an error if the broadcaster fails to start.
///
/// ## Example
///
/// ### Start a broadcaster <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_broadcaster_functions.gleam#L15-L17"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn start_chat_bus() -> Result(Broadcaster(message), StartError) {
///   start_broadcaster()
/// }
/// ```
///
/// Guides: [Push live updates with server-sent events](https://hexdocs.pm/dream/3.0.0/guides/sse.html) and [Build a chat with WebSockets](https://hexdocs.pm/dream/3.0.0/guides/websockets.html).
pub fn start_broadcaster() -> Result(Broadcaster(message), StartError) {
  new_with_initialiser(initialisation_timeout_milliseconds, init_broadcaster)
  |> on_message(handle_broadcaster_message)
  |> start
  |> map(create_broadcaster)
}

/// Subscribe to receive messages from the broadcaster.
///
/// Returns a channel that will receive all messages published
/// to the broadcaster. The calling process owns the channel. When that
/// process stops, the broadcaster removes the channel.
///
/// ## Example
///
/// ### Subscribe <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_broadcaster_functions.gleam#L19-L23"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn listen_to(my_broadcaster: Broadcaster(message)) -> Selector(message) {
///   let channel = subscribe(my_broadcaster)
///   let selector = channel_to_selector(channel)
///   selector
/// }
/// ```
pub fn subscribe(broadcaster: Broadcaster(message)) -> Channel(message) {
  let Broadcaster(subject) = broadcaster
  let subscriber = new_subject()
  send(subject, Subscribe(subject: subscriber, owner: self()))
  Channel(subject: subscriber)
}

/// Publish a message to all subscribers.
///
/// The message will be sent to all channels that have subscribed
/// to this broadcaster.
///
/// ## Example
///
/// ### Publish a message <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_broadcaster_functions.gleam#L25-L27"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn announce(my_broadcaster: Broadcaster(ChatEvent)) -> Nil {
///   publish(my_broadcaster, UserJoined("Alice"))
/// }
/// ```
pub fn publish(broadcaster: Broadcaster(message), message: message) -> Nil {
  let Broadcaster(subject) = broadcaster
  send(subject, Publish(message))
}

/// Unsubscribe a channel from the broadcaster.
///
/// The channel will no longer receive published messages, and the
/// broadcaster stops monitoring the channel's owner for this channel.
/// You do not have to call this before the subscribing process stops: the
/// broadcaster removes the channels of a stopped process automatically.
///
/// ## Example
///
/// ### Unsubscribe a channel <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_broadcaster_functions.gleam#L29-L34"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn leave(
///   my_broadcaster: Broadcaster(message),
///   channel: Channel(message),
/// ) -> Nil {
///   unsubscribe(my_broadcaster, channel)
/// }
/// ```
pub fn unsubscribe(
  broadcaster: Broadcaster(message),
  channel: Channel(message),
) -> Nil {
  let Broadcaster(subject) = broadcaster
  let Channel(subscriber) = channel
  send(subject, Unsubscribe(subscriber))
}

/// Count the channels that are subscribed to the broadcaster.
///
/// Returns an error if the broadcaster does not reply within 5 seconds, for
/// example because it has stopped. A channel whose owner has stopped is
/// counted until the broadcaster handles the down message for that owner.
///
/// ## Example
///
/// ### Count subscribers <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_broadcaster_functions.gleam#L44-L48"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn listener_count(
///   my_broadcaster: Broadcaster(message),
/// ) -> Result(Int, CountError) {
///   count_subscribers(my_broadcaster)
/// }
/// ```
pub fn count_subscribers(
  broadcaster: Broadcaster(message),
) -> Result(Int, CountError) {
  let Broadcaster(subject) = broadcaster
  let reply_subject = new_subject()
  send(subject, CountSubscribers(reply_subject))
  selector_receive(
    new_selector() |> select(reply_subject),
    count_timeout_milliseconds,
  )
  |> replace_error(CountTimeout)
}

/// Convert a channel to a selector for use in WebSocket message loops.
///
/// This allows the channel to be used with `process.Selector` to receive
/// messages in the WebSocket handler's event loop.
///
/// ## Example
///
/// ### Use a channel in a selector <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_broadcaster_functions.gleam#L36-L42"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// pub fn initial_state(
///   my_broadcaster: Broadcaster(message),
/// ) -> #(Int, Option(Selector(message))) {
///   let channel = subscribe(my_broadcaster)
///   let selector = channel_to_selector(channel)
///   #(0, Some(selector))
/// }
/// ```
pub fn channel_to_selector(channel: Channel(message)) -> Selector(message) {
  let Channel(subject) = channel
  new_selector()
  |> select_map(subject, identity)
}

/// Select the broadcaster's own subject and the down messages of all monitors
/// that the broadcaster sets up, so one selector serves every subscriber.
fn init_broadcaster(
  subject: Subject(BroadcasterMessage(message)),
) -> Result(
  Initialised(
    List(Subscriber(message)),
    BroadcasterMessage(message),
    Subject(BroadcasterMessage(message)),
  ),
  String,
) {
  let selector =
    new_selector()
    |> select(subject)
    |> select_monitors(handle_subscriber_down)
  initialised([])
  |> selecting(selector)
  |> returning(subject)
  |> Ok
}

fn create_broadcaster(
  started: Started(Subject(BroadcasterMessage(message))),
) -> Broadcaster(message) {
  Broadcaster(subject: started.data)
}

fn identity(value: a) -> a {
  value
}

fn handle_broadcaster_message(
  subscribers: List(Subscriber(message)),
  message: BroadcasterMessage(message),
) -> Next(List(Subscriber(message)), BroadcasterMessage(message)) {
  case message {
    Subscribe(subject:, owner:) ->
      continue(add_subscriber(subscribers, subject, owner))
    Unsubscribe(subscriber) ->
      continue(remove_subscriber(subscribers, subscriber))
    Publish(value) -> handle_publish(subscribers, value)
    CountSubscribers(reply_to) -> handle_count(subscribers, reply_to)
    SubscriberDown(monitor) ->
      continue(remove_monitored_subscriber(subscribers, monitor))
  }
}

fn handle_publish(
  subscribers: List(Subscriber(message)),
  value: message,
) -> Next(List(Subscriber(message)), BroadcasterMessage(message)) {
  send_to_all_subscribers(subscribers, value)
  continue(subscribers)
}

fn handle_count(
  subscribers: List(Subscriber(message)),
  reply_to: Subject(Int),
) -> Next(List(Subscriber(message)), BroadcasterMessage(message)) {
  send(reply_to, length(subscribers))
  continue(subscribers)
}

/// Monitor the owner of the subject and add the subject as a subscriber.
///
/// `subscribe/1` creates the subject in the calling process, so it sends
/// that process as the owner: every subscriber has an owner to monitor.
fn add_subscriber(
  subscribers: List(Subscriber(message)),
  subject: Subject(message),
  owner: Pid,
) -> List(Subscriber(message)) {
  [Subscriber(subject:, monitor: process.monitor(owner)), ..subscribers]
}

/// The broadcaster monitors only processes, so each down message it gets
/// names a subscriber by its monitor. `Down` gives the monitor for both of
/// its variants.
fn handle_subscriber_down(down: Down) -> BroadcasterMessage(message) {
  SubscriberDown(down.monitor)
}

fn remove_subscriber(
  subscribers: List(Subscriber(message)),
  to_remove: Subject(message),
) -> List(Subscriber(message)) {
  case subscribers {
    [] -> []
    [subscriber, ..rest] -> remove_subscriber_item(subscriber, rest, to_remove)
  }
}

fn remove_subscriber_item(
  subscriber: Subscriber(message),
  rest: List(Subscriber(message)),
  to_remove: Subject(message),
) -> List(Subscriber(message)) {
  case subscriber.subject == to_remove {
    True -> {
      demonitor_process(subscriber.monitor)
      remove_subscriber(rest, to_remove)
    }
    False -> [subscriber, ..remove_subscriber(rest, to_remove)]
  }
}

fn remove_monitored_subscriber(
  subscribers: List(Subscriber(message)),
  down_monitor: Monitor,
) -> List(Subscriber(message)) {
  case subscribers {
    [] -> []
    [subscriber, ..rest] ->
      remove_monitored_subscriber_item(subscriber, rest, down_monitor)
  }
}

fn remove_monitored_subscriber_item(
  subscriber: Subscriber(message),
  rest: List(Subscriber(message)),
  down_monitor: Monitor,
) -> List(Subscriber(message)) {
  case subscriber.monitor == down_monitor {
    True -> remove_monitored_subscriber(rest, down_monitor)
    False -> [subscriber, ..remove_monitored_subscriber(rest, down_monitor)]
  }
}

fn send_to_all_subscribers(
  subscribers: List(Subscriber(message)),
  broadcast_message: message,
) -> Nil {
  case subscribers {
    [] -> Nil
    [subscriber, ..rest] -> handle_delivery(subscriber, rest, broadcast_message)
  }
}

fn handle_delivery(
  subscriber: Subscriber(message),
  rest: List(Subscriber(message)),
  broadcast_message: message,
) -> Nil {
  send(subscriber.subject, broadcast_message)
  send_to_all_subscribers(rest, broadcast_message)
}
