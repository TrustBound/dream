//// Dispatch an incoming HTTP request and apply middleware before sending or upgrading the response.

import dream/dream.{run_route}
import dream/http/request.{
  type BodyReadError, type Request, type RequestBody, Bytes, Request, Stream,
  Text,
}
import dream/internal/routing/built_in_answer.{
  create_plain_text, handle_no_route,
}
import dream/router.{type Route, type Router, find_route}
import dream/servers/mist/request as mist_request
import dream/servers/mist/response.{convert} as _
import gleam/bit_array.{to_string}
import gleam/http/request as http_request
import gleam/http/response.{type Response} as _
import gleam/option.{None, Some}
import gleam/yielder.{type Step, Next, unfold}
import mist.{
  type Chunk, type Connection, type ReadError, type ResponseData, Chunk,
  ExcessBody, read_body, stream,
}

/// Router configuration shared by the requests on a listener.
pub opaque type Handler(context, services) {
  /// Holds the immutable request configuration. Each invocation makes its own context.
  Handler(
    router: Router(context, services),
    max_body_size: Int,
    template_context: context,
    services_instance: services,
    update_context: fn(context, String) -> context,
  )
}

/// Create a request handler that converts Mist requests to Dream requests
///
/// This function creates the main request handler used by the Mist server.
/// It handles the complete request/response cycle:
///
/// 1. Convert Mist request headers/metadata to Dream request
/// 2. Match route to determine if body should be buffered or streamed
/// 3. Read body (buffered) or wrap stream (streaming)
/// 4. Route the request through the router
/// 5. Convert Dream response back to Mist format
/// 6. Run a requested protocol upgrade only after middleware returns.
///
/// ## Parameters
///
/// - `router`: The application's router with all routes configured
/// - `set_max_body_size`: Maximum allowed request body size in bytes. A buffered
///   body over it gets `413 Content Too Large` with the plain-text body
///   `Request body too large`, and the controller doesn't run.
/// - `template_context`: Template context to clone for each request
/// - `services_instance`: Application services (database, cache, etc.)
/// - `update_context`: Function to update context with request-specific data
///
/// ## Returns
///
/// A function that takes a Mist HTTP request and returns a Mist HTTP response.
/// This function is what you pass to `mist.new()`.
///
/// ## Example
///
/// ### Create a Mist handler <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_handler_create.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `handler.create`.
///
/// import dream/context.{type AppContext, AppContext}
/// import dream/http/request.{type Request, Get}
/// import dream/http/response.{type Response, create_text_response}
/// import dream/http/status.{ok}
/// import dream/router.{route, router}
/// import dream/servers/mist/handler.{create, handle_request}
/// import gleam/erlang/process.{send_exit}
/// import gleam/otp/actor.{type StartError, type Started}
/// import gleam/otp/static_supervisor.{type Supervisor}
/// import mist.{bind, new}
///
/// pub fn start(port: Int) -> Result(Started(Supervisor), StartError) {
///   let app_router =
///     router()
///     |> route(method: Get, path: "/", controller: hello, middleware: [])
///   // A Mist handler: each request gets a fresh AppContext, then the router
///   let mist_handler =
///     create(
///       app_router,
///       1_000_000,
///       AppContext(request_id: ""),
///       Nil,
///       with_request_id,
///     )
///   new(handle_request(_, mist_handler))
///   |> bind("127.0.0.1")
///   |> mist.port(port)
///   |> mist.start
/// }
///
/// pub fn stop(started: Started(Supervisor)) -> Nil {
///   send_exit(started.pid)
/// }
///
/// fn hello(_request: Request, _context: AppContext, _services: Nil) -> Response {
///   create_text_response(ok, "Hello")
/// }
///
/// fn with_request_id(_context: AppContext, request_id: String) -> AppContext {
///   AppContext(request_id: request_id)
/// }
/// ```
pub fn create(
  router: Router(context, services),
  max_body_size: Int,
  template_context: context,
  services_instance: services,
  update_context: fn(context, String) -> context,
) -> Handler(context, services) {
  Handler(
    router,
    max_body_size,
    template_context,
    services_instance,
    update_context,
  )
}

/// Routes one transport request using the immutable listener configuration.
/// The request stays local until the final response selects a protocol.
///
/// ## Example
///
/// ### Create a Mist handler <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_handler_create.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `handler.create`.
///
/// import dream/context.{type AppContext, AppContext}
/// import dream/http/request.{type Request, Get}
/// import dream/http/response.{type Response, create_text_response}
/// import dream/http/status.{ok}
/// import dream/router.{route, router}
/// import dream/servers/mist/handler.{create, handle_request}
/// import gleam/erlang/process.{send_exit}
/// import gleam/otp/actor.{type StartError, type Started}
/// import gleam/otp/static_supervisor.{type Supervisor}
/// import mist.{bind, new}
///
/// pub fn start(port: Int) -> Result(Started(Supervisor), StartError) {
///   let app_router =
///     router()
///     |> route(method: Get, path: "/", controller: hello, middleware: [])
///   // A Mist handler: each request gets a fresh AppContext, then the router
///   let mist_handler =
///     create(
///       app_router,
///       1_000_000,
///       AppContext(request_id: ""),
///       Nil,
///       with_request_id,
///     )
///   new(handle_request(_, mist_handler))
///   |> bind("127.0.0.1")
///   |> mist.port(port)
///   |> mist.start
/// }
///
/// pub fn stop(started: Started(Supervisor)) -> Nil {
///   send_exit(started.pid)
/// }
///
/// fn hello(_request: Request, _context: AppContext, _services: Nil) -> Response {
///   create_text_response(ok, "Hello")
/// }
///
/// fn with_request_id(_context: AppContext, request_id: String) -> AppContext {
///   AppContext(request_id: request_id)
/// }
/// ```
pub fn handle_request(
  mist_request: http_request.Request(Connection),
  handler: Handler(context, services),
) -> Response(ResponseData) {
  let Handler(
    router,
    max_body_size,
    template_context,
    services_instance,
    update_context,
  ) = handler
  let #(partial_request, request_id) =
    mist_request.request_to_metadata(mist_request)

  case find_route(router, partial_request) {
    Some(#(route, params)) -> {
      // Create context for this request by updating template with request_id
      let request_context = update_context(template_context, request_id)

      // Process body and route request
      handle_routed_request(
        mist_request,
        partial_request,
        route,
        params,
        max_body_size,
        request_context,
        services_instance,
      )
    }

    // 405 or 404: answer at once, without reading the body
    None -> convert(mist_request, handle_no_route(router, partial_request))
  }
}

fn handle_routed_request(
  mist_request: http_request.Request(Connection),
  partial_request: Request,
  route: Route(context, services),
  params: List(#(String, String)),
  max_body_size: Int,
  request_context: context,
  services_instance: services,
) -> Response(ResponseData) {
  // 3. DECIDE: Stream or Buffer?
  let final_request_result =
    create_route_request(route, mist_request, partial_request, max_body_size)

  case final_request_result {
    Ok(final_request) ->
      run_route(
        route,
        final_request,
        params,
        request_context,
        services_instance,
      )
      |> convert(mist_request, _)
    Error(response) -> response
  }
}

fn build_streaming_request(
  mist_request: http_request.Request(Connection),
  partial_request: Request,
) -> Result(Request, Response(ResponseData)) {
  case stream(mist_request) {
    Ok(chunk_provider) -> {
      let chunks = unfold(chunk_provider, stream_unfolder)
      Ok(Request(..partial_request, body: Stream(chunks)))
    }
    Error(ExcessBody) | Error(mist.MalformedBody) ->
      Error(unreadable_body_answer(mist_request))
  }
}

/// Reads the next chunk, 64 KB at most. A read that fails gives one
/// `Error(MalformedBody)` item, and the stream ends after it, so a body that
/// stopped early never looks like a stream that ended. `mist.stream` reports
/// every read failure of a body stream as `MalformedBody`.
fn stream_unfolder(
  provider: fn(Int) -> Result(Chunk, ReadError),
) -> Step(Result(BitArray, BodyReadError), fn(Int) -> Result(Chunk, ReadError)) {
  case provider(65_536) {
    Ok(Chunk(data, next_provider)) -> Next(Ok(data), next_provider)
    Ok(mist.Done) -> yielder.Done
    Error(ExcessBody) | Error(mist.MalformedBody) ->
      Next(Error(request.MalformedBody), get_end_of_body)
  }
}

/// The provider after a failed read: the stream has no more items.
fn get_end_of_body(_size: Int) -> Result(Chunk, ReadError) {
  Ok(mist.Done)
}

/// The HTTP server refuses a body over the limit with `ExcessBody`: a body
/// whose `content-length` is over it before the read, and a chunked or HTTP/2
/// body when it grows over it.
fn build_buffered_request(
  mist_request: http_request.Request(Connection),
  partial_request: Request,
  max_body_size: Int,
) -> Result(Request, Response(ResponseData)) {
  case read_body(mist_request, max_body_limit: max_body_size) {
    Ok(request_with_body) ->
      Ok(
        Request(..partial_request, body: buffered_body(request_with_body.body)),
      )
    Error(ExcessBody) -> Error(too_large_answer(mist_request))
    Error(mist.MalformedBody) -> Error(unreadable_body_answer(mist_request))
  }
}

/// A body that is valid UTF-8 becomes `Text`. Any other body keeps its exact
/// bytes as `Bytes`, so a binary upload is never replaced by an empty string.
fn buffered_body(bytes: BitArray) -> RequestBody {
  case to_string(bytes) {
    Ok(text) -> Text(text)
    Error(Nil) -> Bytes(bytes)
  }
}

/// 413 Content Too Large (RFC 9110, section 15.5.14): the buffered body is
/// over `set_max_body_size`.
fn too_large_answer(
  mist_request: http_request.Request(Connection),
) -> Response(ResponseData) {
  plain_text_answer(mist_request, 413, "Request body too large")
}

/// 400 Bad Request: the body stopped early, or its chunks are malformed.
fn unreadable_body_answer(
  mist_request: http_request.Request(Connection),
) -> Response(ResponseData) {
  plain_text_answer(mist_request, 400, "Request body could not be read")
}

/// Every answer that the handler gives itself, with no controller, is a short
/// plain-text body.
fn plain_text_answer(
  mist_request: http_request.Request(Connection),
  status: Int,
  text: String,
) -> Response(ResponseData) {
  convert(mist_request, create_plain_text(status, text))
}

fn create_route_request(
  route: Route(context, services),
  mist_request: http_request.Request(Connection),
  partial_request: Request,
  max_body_size: Int,
) {
  case route.streaming {
    True -> build_streaming_request(mist_request, partial_request)
    False ->
      build_buffered_request(mist_request, partial_request, max_body_size)
  }
}
