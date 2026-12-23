//// Streaming API reference: function signatures
////
//// Each constant holds a real Dream function under its full type, so the
//// tests fail when a signature changes.

import dream/dream.{type Dream}
import dream/http/request.{type Method, type Request}
import dream/http/response.{
  type Response, create_sse_response, create_stream_response,
}
import dream/router.{type Router, route_stream}
import dream/servers/mist/server.{set_max_body_size}
import dream/servers/mist/sse.{
  type Action, type Event, type EventError, type SSEConnection,
  create_continuation, create_continuation_with_selector, handle_event,
  set_event_id, set_event_name, set_event_retry,
}
import gleam/erlang/process.{type Selector, type Subject}
import gleam/option.{type Option}
import gleam/yielder.{type Yielder}
import mist.{type Builder, type Connection, type ResponseData}

pub const stream_response: fn(Int, Yielder(BitArray), String) -> Response =
  create_stream_response

pub const sse_response: fn(Int, Yielder(BitArray), String) -> Response =
  create_sse_response

pub const upgrade_to_sse: fn(
  Request,
  deps,
  fn(Subject(message), deps) -> #(state, Option(Selector(message))),
  fn(state, message, SSEConnection, deps) -> Action(state, message),
) -> Response = sse.upgrade_to_sse

pub const send_event: fn(SSEConnection, Event) -> Result(Nil, EventError) =
  handle_event

pub const event: fn(String) -> Event = sse.event

pub const event_name: fn(Event, String) -> Event = set_event_name

pub const event_id: fn(Event, String) -> Event = set_event_id

pub const event_retry: fn(Event, Int) -> Event = set_event_retry

pub const continue_connection: fn(state) -> Action(state, message) =
  create_continuation

pub const continue_connection_with_selector: fn(state, Selector(message)) ->
  Action(state, message) = create_continuation_with_selector

pub const stop_connection: fn() -> Action(state, message) = sse.stop_connection

pub const stream_route: fn(
  Router(context, services),
  Method,
  String,
  fn(Request, context, services) -> Response,
  List(
    fn(Request, context, services, fn(Request, context, services) -> Response) ->
      Response,
  ),
) -> Router(context, services) = route_stream

pub const route: fn(
  Router(context, services),
  Method,
  String,
  fn(Request, context, services) -> Response,
  List(
    fn(Request, context, services, fn(Request, context, services) -> Response) ->
      Response,
  ),
) -> Router(context, services) = router.route

pub const max_body_size: fn(
  Dream(Builder(Connection, ResponseData), context, services, router_state),
  Int,
) -> Dream(Builder(Connection, ResponseData), context, services, router_state) =
  set_max_body_size
