//// Your Dream app's entry point
////
//// Guides: [Build your first Dream server](https://hexdocs.pm/dream/3.0.0/guides/getting-started.html), [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html), [Serve HTTPS and HTTP/2](https://hexdocs.pm/dream/3.0.0/guides/http2.html) and [Deploy with Docker](https://hexdocs.pm/dream/3.0.0/guides/deployment.html).
////
//// This module is where your web application starts. It provides a builder pattern
//// for configuring and starting a Dream server using Mist (the BEAM's HTTP server).
////
//// ## Quick Start
////
//// ### Start a server <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_quick_start.gleam#L3-L13"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// import dream/http/api.{create_text_response, ok}
//// import dream/http/request.{Get}
//// import dream/router.{route}
//// import dream/servers/mist/server.{listen, router, server}
////
//// pub fn main() {
////   let assert Ok(Nil) =
////     server()
////     |> router(create_router())
////     |> listen(3000)
//// }
//// ```
////
//// The builder pattern lets you configure your server step by step. Start with `new()`,
//// optionally set custom context and services, add your router, then call `listen()`.
////
//// ## Builder Order
////
//// Call `context()` and `services()` before `router()`, then `listen()`.
//// `bind()`, `set_max_body_size()` and `tls()` work at any point before `listen()`.
//// The compiler enforces this order:
////
//// - A router's type includes the context and services types:
////   `Router(context, services)`. `context()` and `services()` change those
////   types, so a router given before them cannot stay in the app. Thus
////   `context()` and `services()` accept only an app that has no router yet
////   (its type ends in `NoRouter`), and calling them after `router()` is a
////   type error.
//// - `listen()` and `start_with_handle()` accept only an app that has a
////   router (its type ends in `Router(context, services)`), so an app
////   without a router does not compile.
////
//// ## Custom Context and Services
////
//// By default, Dream uses `EmptyContext` (no per-request data) and `EmptyServices` (no shared
//// dependencies). For most production apps, you'll want to define your own types:
////
//// ### Use your own context and services <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_custom_context.gleam#L4-L11"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// import dream/http/api.{create_text_response, ok}
//// import dream/http/request.{Get}
//// import dream/router.{type Router, route}
//// import dream/servers/mist/server.{context, listen, router, server, services}
//// import gleam/option.{type Option, None, Some}
////
//// pub type MyContext {
////   MyContext(request_id: String, user: Option(User), session: Session)
//// ```
////
//// The type system ensures your controllers receive the correct context type.

import dream/context.{type EmptyContext, EmptyContext}
import dream/dream.{
  type Dream, type NoRouter, type Tls, NoRouter, RisksUnderstood, Tls,
  get_bind_interface, get_context, get_max_body_size, get_router, get_server,
  get_services, get_shutdown_timeout, get_tls, set_shutdown_timeout, set_tls,
}
import dream/router.{type EmptyServices, type Router, EmptyServices}
import dream/servers/mist/handler.{type Handler, handle_request}
import dream/servers/mist/port_probe.{is_in_use}
import gleam/bytes_tree
import gleam/erlang/process.{type Pid, sleep_forever}
import gleam/http/request.{type Request as ServerRequest}
import gleam/http/response.{type Response, set_body} as http_response
import gleam/int.{to_string}
import gleam/list.{find}
import gleam/option.{type Option, None, Some}
import gleam/otp/actor.{type StartError, type Started, InitFailed}
import gleam/result.{map, try}
import mist.{
  type Builder, type Connection, type ResponseData, Bytes, drain, start,
  with_shutdown_timeout, with_tls,
}
import simplifile.{is_file}

/// Handle to a running server process
///
/// Returned by `start_with_handle()` and used by `stop()` to stop the server.
pub opaque type ServerHandle {
  ServerHandle(process_pid: Pid)
}

/// Create a new Dream server with defaults
///
/// Returns a server configured with `EmptyContext` (no per-request data),
/// `EmptyServices` (no dependencies) and no router (`NoRouter`). For simple
/// applications, you only need to add a router. For more complex apps, use
/// `context()` and `services()` to provide your own types before you call
/// `router()`.
///
/// ## Simple Example (no context or services)
///
/// ### Serve a router <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_new.gleam#L3-L13"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/request.{Get}
/// import dream/router.{route}
/// import dream/servers/mist/server.{listen, router, server}
///
/// pub fn main() {
///   let assert Ok(Nil) =
///     server()
///     |> router(my_router())
///     |> listen(3000)
/// }
/// ```
///
/// ## With Custom Context and Services
///
/// ### Add context and services <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_new_with_context.gleam#L4-L38"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/request.{Get}
/// import dream/router.{type Router, route}
/// import dream/servers/mist/server.{context, listen, router, server, services}
/// import gleam/option.{type Option, None}
///
/// pub type MyContext {
///   MyContext(request_id: String, user: Option(String))
/// }
///
/// pub type Services {
///   Services(greeting: String)
/// }
///
/// pub fn main() {
///   let assert Ok(Nil) =
///     server()
///     |> context(MyContext(request_id: "", user: None))
///     |> services(my_services())
///     |> router(my_router())
///     |> listen(3000)
/// }
///
/// pub fn my_services() -> Services {
///   Services(greeting: "Hello from Dream")
/// }
///
/// pub fn my_router() -> Router(MyContext, Services) {
///   router.router()
///   |> route(method: Get, path: "/", controller: index, middleware: [])
/// }
///
/// fn index(_request, _context: MyContext, services: Services) {
///   create_text_response(ok, services.greeting)
/// }
/// ```
///
/// Guide: [Build your first Dream server](https://hexdocs.pm/dream/3.0.0/guides/getting-started.html).
pub fn server() -> Dream(
  Builder(Connection, ResponseData),
  EmptyContext,
  EmptyServices,
  NoRouter,
) {
  dream.create(
    server: mist.new(handle_unrouted_request),
    router: NoRouter,
    context: EmptyContext,
    services: EmptyServices,
    // Sensible default for buffered bodies: 10MB
    max_body_size: 10_000_000,
    bind_interface: None,
  )
}

/// Set a custom context type for your application
///
/// Use this to replace the default `EmptyContext` with your own context type that holds
/// user authentication, session data, or any other per-request information.
/// The type system tracks your context through middleware and controllers.
///
/// Call `context()` before `router()`. A router's type includes the context
/// type, so `context()` accepts only an app that has no router yet. Calling it
/// after `router()` is a compile error.
///
/// ## Example
///
/// ### Set a custom context <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_context.gleam#L3-L48"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/request.{Get}
/// import dream/router.{type Router, route}
/// import dream/servers/mist/server.{context, listen, router, server, services}
/// import gleam/option.{type Option, None, Some}
///
/// pub type MyContext {
///   MyContext(request_id: String, user: Option(User))
/// }
///
/// pub type User {
///   User(name: String)
/// }
///
/// pub type Services {
///   Services(greeting: String)
/// }
///
/// pub fn main() {
///   let assert Ok(Nil) =
///     server()
///     |> context(MyContext(request_id: "", user: None))
///     |> services(my_services())
///     |> router(my_router())
///     |> listen(3000)
/// }
///
/// pub fn my_services() -> Services {
///   Services(greeting: "Hello")
/// }
///
/// pub fn my_router() -> Router(MyContext, Services) {
///   router.router()
///   |> route(method: Get, path: "/", controller: index, middleware: [])
/// }
///
/// fn index(_request, context: MyContext, services: Services) {
///   create_text_response(ok, services.greeting <> ", " <> user_name(context.user))
/// }
///
/// fn user_name(user: Option(User)) -> String {
///   case user {
///     Some(User(name:)) -> name
///     None -> "guest"
///   }
/// }
/// ```
///
/// Guide: [Route requests and add middleware](https://hexdocs.pm/dream/3.0.0/guides/routing.html).
pub fn context(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    _old_context,
    services,
    NoRouter,
  ),
  new_context: context,
) -> Dream(Builder(Connection, ResponseData), context, services, NoRouter) {
  dream.create(
    server: get_server(dream_instance, risks_understood: RisksUnderstood),
    router: NoRouter,
    context: new_context,
    services: get_services(dream_instance),
    max_body_size: get_max_body_size(dream_instance),
    bind_interface: get_bind_interface(dream_instance),
  )
  |> set_tls(get_tls(dream_instance))
  |> set_shutdown_timeout(get_shutdown_timeout(dream_instance))
}

/// Provide your application's services
///
/// Services are shared dependencies available to all requests—database connections,
/// HTTP clients, caches, etc. Define a type that holds all your services and pass it here.
///
/// Call `services()` before `router()`. A router's type includes the services
/// type, so `services()` accepts only an app that has no router yet. Calling it
/// after `router()` is a compile error.
///
/// ## Example
///
/// ### Provide services <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_services.gleam#L3-L32"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/request.{Get}
/// import dream/router.{type Router, route}
/// import dream/servers/mist/server.{listen, router, server, services}
///
/// pub type Services {
///   Services(database: Connection, cache: Cache)
/// }
///
/// pub type Connection {
///   Connection(url: String)
/// }
///
/// pub type Cache {
///   Cache(entries: List(#(String, String)))
/// }
///
/// pub fn initialize_services() -> Services {
///   let database = connect_to_database()
///   let cache = create_cache()
///   Services(database: database, cache: cache)
/// }
///
/// pub fn main() {
///   let assert Ok(Nil) =
///     server()
///     |> services(initialize_services())
///     |> router(my_router())
///     |> listen(3000)
/// }
/// ```
///
/// Guide: [Route requests and add middleware](https://hexdocs.pm/dream/3.0.0/guides/routing.html).
pub fn services(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    EmptyServices,
    NoRouter,
  ),
  services_instance: services,
) -> Dream(Builder(Connection, ResponseData), context, services, NoRouter) {
  dream.create(
    server: get_server(dream_instance, risks_understood: RisksUnderstood),
    router: NoRouter,
    context: get_context(dream_instance),
    services: services_instance,
    max_body_size: get_max_body_size(dream_instance),
    bind_interface: get_bind_interface(dream_instance),
  )
  |> set_tls(get_tls(dream_instance))
  |> set_shutdown_timeout(get_shutdown_timeout(dream_instance))
}

/// Provide your application's router
///
/// The router defines which controllers handle which requests. It must be configured
/// with the same context and services types you've set up, which the type system enforces.
///
/// Call `router()` once, after `context()` and `services()`. It accepts only
/// an app that has no router yet (`NoRouter`), and returns an app whose type
/// holds the `Router(context, services)`. Only that app can `listen()`.
///
/// ## Example
///
/// ### Provide a router <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_router.gleam#L3-L35"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/error.{get_error_message}
/// import dream/http/request.{type Request, Get, get_string_param}
/// import dream/router.{type Router, route}
/// import dream/servers/mist/server.{context, listen, router, server, services}
///
/// pub type MyContext {
///   MyContext(request_id: String)
/// }
///
/// pub type Services {
///   Services(greeting: String)
/// }
///
/// pub fn create_router() -> Router(MyContext, Services) {
///   router.router()
///   |> route(method: Get, path: "/", controller: index, middleware: [])
///   |> route(
///     method: Get,
///     path: "/users/:id",
///     controller: show_user,
///     middleware: [],
///   )
/// }
///
/// pub fn main() {
///   let assert Ok(Nil) =
///     server()
///     |> context(MyContext(request_id: ""))
///     |> services(initialize_services())
///     |> router(create_router())
///     |> listen(3000)
/// }
/// ```
///
/// Guide: [Route requests and add middleware](https://hexdocs.pm/dream/3.0.0/guides/routing.html).
pub fn router(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    NoRouter,
  ),
  router_instance: Router(context, services),
) -> Dream(
  Builder(Connection, ResponseData),
  context,
  services,
  Router(context, services),
) {
  dream.create(
    server: get_server(dream_instance, risks_understood: RisksUnderstood),
    router: router_instance,
    context: get_context(dream_instance),
    services: get_services(dream_instance),
    max_body_size: get_max_body_size(dream_instance),
    bind_interface: get_bind_interface(dream_instance),
  )
  |> set_tls(get_tls(dream_instance))
  |> set_shutdown_timeout(get_shutdown_timeout(dream_instance))
}

/// Set the network interface to bind to
///
/// Defaults to binding to all interfaces. Use "localhost" or "127.0.0.1" to only
/// accept local connections, or "0.0.0.0" to accept connections from any network interface.
///
/// ## Example
///
/// ### Accept local connections only <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_bind.gleam#L3-L33"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/request.{Get}
/// import dream/router.{route}
/// import dream/servers/mist/server.{bind, listen, router, server, services}
///
/// pub type Services {
///   Services(greeting: String)
/// }
///
/// pub fn main() {
///   // Only accept local connections
///   let assert Ok(Nil) =
///     server()
///     |> services(my_services())
///     |> router(my_router())
///     |> bind("localhost")
///     |> listen(3000)
/// }
///
/// pub fn my_services() -> Services {
///   Services(greeting: "Hello from localhost")
/// }
///
/// pub fn my_router() {
///   router.router()
///   |> route(method: Get, path: "/", controller: index, middleware: [])
/// }
///
/// fn index(_request, _context, services: Services) {
///   create_text_response(ok, services.greeting)
/// }
/// ```
///
/// Guide: [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html).
pub fn bind(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    router_state,
  ),
  interface: String,
) -> Dream(Builder(Connection, ResponseData), context, services, router_state) {
  dream.create(
    server: mist.bind(
      get_server(dream_instance, risks_understood: RisksUnderstood),
      interface,
    ),
    router: get_router(dream_instance),
    context: get_context(dream_instance),
    services: get_services(dream_instance),
    max_body_size: get_max_body_size(dream_instance),
    bind_interface: Some(interface),
  )
  |> set_tls(get_tls(dream_instance))
  |> set_shutdown_timeout(get_shutdown_timeout(dream_instance))
}

/// Set maximum request body size in bytes
///
/// A buffered request body larger than this gets `413 Content Too Large` with
/// the plain-text body `Request body too large`, and the controller doesn't
/// run. A request whose `content-length` is over the limit gets the 413 before
/// the server reads the body. A chunked body gets it when the read ends, or on
/// HTTP/2 when the body grows over the limit. The default is 10_000_000 bytes
/// (10MB), which is a safe limit for typical JSON and form payloads. Streaming
/// routes are not affected by this limit.
///
/// ## Example
///
/// ### Limit the body size <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_max_body_size.gleam#L3-L23"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{bad_request, create_text_response, ok}
/// import dream/http/request.{
///   type Request, InvalidUtf8, MalformedBody, Post, ReadFailed, get_body_as_string,
/// }
/// import dream/router.{route}
/// import dream/servers/mist/server.{
///   listen, router, server, services, set_max_body_size,
/// }
///
/// pub type Services {
///   Services(greeting: String)
/// }
///
/// pub fn main() {
///   // Limit request bodies to 10MB
///   let assert Ok(Nil) =
///     server()
///     |> services(my_services())
///     |> router(my_router())
///     |> set_max_body_size(10_000_000)
///     |> listen(3000)
/// ```
///
/// Guide: [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html).
pub fn set_max_body_size(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    router_state,
  ),
  size: Int,
) -> Dream(Builder(Connection, ResponseData), context, services, router_state) {
  dream.create(
    server: get_server(dream_instance, risks_understood: RisksUnderstood),
    router: get_router(dream_instance),
    context: get_context(dream_instance),
    services: get_services(dream_instance),
    max_body_size: size,
    bind_interface: get_bind_interface(dream_instance),
  )
  |> set_tls(get_tls(dream_instance))
  |> set_shutdown_timeout(get_shutdown_timeout(dream_instance))
}

/// Set how long, in milliseconds, a stopping server waits for running requests
///
/// When the platform stops the app with `SIGTERM`, a server that `listen()`
/// started drains before the Erlang VM stops. It closes the listening socket
/// and the idle keep-alive connections at once. Each running request gets its
/// full response, with `connection: close`. When the time ends, the server
/// closes the connections that remain. The default is 30_000 (30 seconds),
/// the time that Kubernetes waits after `SIGTERM` before it kills the app.
/// Set a time that is shorter than the grace period of your platform:
/// Docker waits 10 seconds.
///
/// `shutdown_gracefully()` takes its own time, and `stop()` does not wait.
///
/// ## Example
///
/// ### Wait at most 8 seconds on SIGTERM <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_shutdown_timeout.gleam#L3-L17"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/request.{Get}
/// import dream/router.{route}
/// import dream/servers/mist/server.{listen, router, server, shutdown_timeout}
///
/// pub fn main() {
///   let assert Ok(Nil) = listen(app(), 3000)
/// }
///
/// pub fn app() {
///   server()
///   |> router(my_router())
///   // Docker waits 10 seconds after SIGTERM before it kills the app
///   |> shutdown_timeout(8000)
/// }
/// ```
///
/// Guide: [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html).
pub fn shutdown_timeout(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    router_state,
  ),
  milliseconds: Int,
) -> Dream(Builder(Connection, ResponseData), context, services, router_state) {
  set_shutdown_timeout(dream_instance, milliseconds)
}

/// Serve HTTPS with a certificate and key
///
/// Both arguments are paths to PEM files. Over HTTPS, clients and the server
/// agree on HTTP/2 during the TLS handshake (ALPN), and clients that do not
/// ask for HTTP/2 get HTTP/1.1. Browsers use HTTP/2 only over HTTPS.
///
/// Without `tls()`, the server serves plain HTTP: HTTP/1.1, and HTTP/2 for
/// clients that send it from the start (prior knowledge).
///
/// If a file does not exist, `listen()` and `start_with_handle()` return
/// `Error(InitFailed("TLS file not found: <path>"))`.
///
/// ### Serve HTTPS <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/server_tls.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Doc comment example: dream/servers/mist/tls
/// ////
/// //// A server that serves HTTPS, with HTTP/2 for clients that ask for it.
///
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/request.{Get}
/// import dream/router.{route}
/// import dream/servers/mist/server.{router, server, start_with_handle, tls}
///
/// pub fn start(certfile: String, keyfile: String, port: Int) {
///   server()
///   |> router(
///     router.router()
///     |> route(method: Get, path: "/", controller: index, middleware: []),
///   )
///   |> tls(certfile:, keyfile:)
///   |> start_with_handle(port)
/// }
///
/// fn index(_request, _context, _services) {
///   create_text_response(ok, "Hello over HTTPS")
/// }
/// ```
///
/// Guide: [Serve HTTPS and HTTP/2](https://hexdocs.pm/dream/3.0.0/guides/http2.html).
pub fn tls(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    router_state,
  ),
  certfile certfile: String,
  keyfile keyfile: String,
) -> Dream(Builder(Connection, ResponseData), context, services, router_state) {
  set_tls(dream_instance, Some(Tls(certfile: certfile, keyfile: keyfile)))
}

/// Start the server and listen for requests
///
/// Starts the server on the specified port and blocks forever. This is what you call
/// in your `main()` function. On `SIGTERM`, the server drains before the
/// Erlang VM stops: see `shutdown_timeout()`.
///
/// When the server starts, `listen()` does not return. When the server cannot
/// start, `listen()` returns `Error` with the start error at once, for example
/// `Error(InitFailed("Port 3000 already in use on 0.0.0.0. ..."))`.
///
/// In `main()`, use `let assert Ok(Nil) =` on the result. A server that cannot
/// start is a fault in the deployment, so the program stops with the error
/// and a non-zero exit code, and the platform can start it again.
///
/// `listen()` accepts only an app that has a router: an app without a call to
/// `router()` does not compile. `services()` is optional: the default services
/// are `EmptyServices`.
///
/// ## Example
///
/// ### Start the server <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_listen.gleam#L3-L31"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/request.{Get}
/// import dream/router.{type Router, route}
/// import dream/servers/mist/server.{listen, router, server, services}
///
/// pub type Services {
///   Services(greeting: String)
/// }
///
/// pub fn main() {
///   let assert Ok(Nil) =
///     server()
///     |> services(initialize_services())
///     |> router(create_router())
///     |> listen(3000)
/// }
///
/// pub fn initialize_services() -> Services {
///   Services(greeting: "Hello from Dream")
/// }
///
/// pub fn create_router() -> Router(context, Services) {
///   router.router()
///   |> route(method: Get, path: "/", controller: index, middleware: [])
/// }
///
/// fn index(_request, _context, services: Services) {
///   create_text_response(ok, services.greeting)
/// }
/// ```
///
/// Guide: [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html).
pub fn listen(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    Router(context, services),
  ),
  port: Int,
) -> Result(Nil, StartError) {
  use started <- map(start_listener(dream_instance, port))
  shutdown_on_sigterm(started.pid)
  sleep_forever()
}

/// Start the server and return a handle for stopping it
///
/// Like `listen()`, but returns immediately with a `ServerHandle` that can be used
/// to stop the server programmatically. Useful for tests and programmatic server control.
/// Like `listen()`, it accepts only an app that has a router.
///
/// ## Example
///
/// ### Start and stop a test server <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_listen_with_handle.gleam#L3-L38"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/request.{Get}
/// import dream/http/response.{create_text_response}
/// import dream/http/status.{ok}
/// import dream/router.{route}
/// import dream/servers/mist/server.{router, server, start_with_handle, stop}
/// import dream_http_client/client.{
///   type HttpResponse, type SendError, body_text, host, new, path, scheme, send,
/// }
/// import gleam/http.{Http}
/// import gleam/result.{replace_error}
///
/// pub fn test_server(port: Int) -> Result(String, String) {
///   // Start server and get handle
///   let started =
///     server()
///     |> router(test_router())
///     |> start_with_handle(port)
///
///   case started {
///     Ok(handle) -> {
///       // Make test requests
///       let response =
///         new()
///         |> scheme(Http)
///         |> host("localhost")
///         |> client.port(port)
///         |> path("/test")
///         |> send()
///
///       // Stop the server
///       stop(handle)
///       response_body(response)
///     }
///     Error(_start_error) -> Error("server did not start")
///   }
/// }
/// ```
///
/// Guides: [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html) and [Test your controllers and your app](https://hexdocs.pm/dream/3.0.0/guides/testing.html).
pub fn start_with_handle(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    Router(context, services),
  ),
  port: Int,
) -> Result(ServerHandle, StartError) {
  case start_listener(dream_instance, port) {
    Ok(started) -> Ok(ServerHandle(process_pid: started.pid))
    Error(error) -> Error(error)
  }
}

/// Stop a server that was started with `start_with_handle()`
///
/// Stops the server and returns when it is down, so the port is free for a new
/// server when `stop` returns. You can call it from any process, not only from
/// the process that started the server.
///
/// `stop` does not wait for running requests. The server closes the listening
/// socket and every connection at once, then its supervisor exits with reason
/// `normal`. The process that started the server keeps running. A request
/// that is in progress when `stop` is called does not get a response: its
/// connection closes. To let running requests finish, use
/// `shutdown_gracefully()`.
///
/// `stop` is idempotent. If the server is already down, `stop` returns `Nil`
/// and does not crash the caller.
///
/// Note: In tests, you typically don't need to call this - the server will
/// be cleaned up automatically when the test process exits.
///
/// ## Example
///
/// ### Stop a server <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_stop.gleam#L3-L20"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/request.{Get}
/// import dream/router.{route}
/// import dream/servers/mist/server.{router, server, start_with_handle, stop}
/// import gleam/otp/actor.{type StartError}
/// import gleam/result.{map}
///
/// pub fn test_server(port: Int) -> Result(Nil, StartError) {
///   let started =
///     server()
///     |> router(test_router())
///     |> start_with_handle(port)
///
///   // ... use server ...
///
///   // Optional - server will be cleaned up automatically when test exits
///   map(started, stop)
/// }
/// ```
///
/// Guide: [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html).
pub fn stop(handle: ServerHandle) -> Nil {
  shutdown_gracefully(handle, within: 0)
}

/// Shut a server down, and let its running requests finish first
///
/// The server closes the listening socket at once, so a new connection is
/// refused. It closes each idle keep-alive connection at once. Each running
/// request gets its full response, with `connection: close`. When the
/// running requests are done, or when `within` milliseconds end, the server
/// closes the connections that remain and stops. `shutdown_gracefully` returns
/// when the server is down.
///
/// After a response with `connection: close`, the server waits for the client
/// to close the connection, at most 5 seconds. A client such as `curl` closes
/// it at once.
///
/// `shutdown_gracefully(handle, within: 0)` is the same as `stop(handle)`. Like
/// `stop`, it is idempotent.
///
/// ## Example
///
/// ### Shut down a server gracefully <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_server_shutdown_gracefully.gleam#L3-L19"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream/http/api.{create_text_response, ok}
/// import dream/http/request.{Get}
/// import dream/router.{route}
/// import dream/servers/mist/server.{
///   router, server, shutdown_gracefully, start_with_handle,
/// }
/// import gleam/otp/actor.{type StartError}
/// import gleam/result.{map}
///
/// pub fn serve_then_stop(port: Int) -> Result(Nil, StartError) {
///   let started =
///     server()
///     |> router(app_router())
///     |> start_with_handle(port)
///
///   // Let running requests finish, but wait at most 30 seconds
///   map(started, shutdown_gracefully(_, within: 30_000))
/// ```
///
/// Guide: [Start, stop and troubleshoot the server](https://hexdocs.pm/dream/3.0.0/guides/operating.html).
pub fn shutdown_gracefully(handle: ServerHandle, within timeout: Int) -> Nil {
  case handle {
    ServerHandle(process_pid) -> {
      drain(process_pid, within: timeout)
      stop_supervisor(process_pid)
    }
  }
}

/// Stops the supervisor with `gen_server:stop/1` and waits until it is down.
/// See `dream_mist_server_ffi.erl` for why this works from any process.
@external(erlang, "dream_mist_server_ffi", "stop_supervisor")
fn stop_supervisor(supervisor_pid: Pid) -> Nil

/// Makes `SIGTERM` stop the server before the Erlang VM stops, so that the
/// server drains. See `dream_mist_sigterm.erl`.
@external(erlang, "dream_mist_sigterm", "install")
fn shutdown_on_sigterm(supervisor_pid: Pid) -> Nil

/// Helper function to update context with request_id
/// This is a simple implementation that just returns the template context
/// Most applications don't need request_id in their context
/// If you need request_id, consider using middleware or logging
fn update_context_with_request_id(
  template_context: context,
  _request_id: String,
) -> context {
  // Just return the template context as-is
  // Applications that need request_id can provide custom middleware
  template_context
}

fn format_bind_label(interface: Option(String)) -> String {
  option.unwrap(interface, "localhost")
}

fn port_in_use_error(port: Int, bind_label: String) -> StartError {
  let message =
    "Port "
    <> to_string(port)
    <> " already in use on "
    <> bind_label
    <> ". Stop the process using that port or choose a different one."
  InitFailed(message)
}

fn build_handler(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    Router(context, services),
  ),
) -> Handler(context, services) {
  handler.create(
    get_router(dream_instance),
    get_max_body_size(dream_instance),
    get_context(dream_instance),
    get_services(dream_instance),
    update_context_with_request_id,
  )
}

fn build_server(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    router_state,
  ),
  configuration: Handler(context, services),
  port: Int,
) -> Builder(Connection, ResponseData) {
  let server_with_handler = mist.new(handle_request(_, configuration))
  let server_with_interface =
    set_bind_interface(dream_instance, server_with_handler)
  let server_with_tls = case get_tls(dream_instance) {
    Some(Tls(certfile:, keyfile:)) ->
      with_tls(server_with_interface, certfile:, keyfile:)
    None -> server_with_interface
  }
  server_with_tls
  |> with_shutdown_timeout(get_shutdown_timeout(dream_instance))
  |> mist.port(port)
}

fn validate_tls_files(tls: Option(Tls)) -> Result(Nil, StartError) {
  case tls {
    None -> Ok(Nil)
    Some(Tls(certfile:, keyfile:)) ->
      [certfile, keyfile]
      |> find(is_missing_file)
      |> map(create_missing_file_error)
      |> map(Error)
      |> result.unwrap(Ok(Nil))
  }
}

/// Internal function to start the server. It returns as soon as the server
/// runs: Ok with the Started info, or Error with the StartError.
fn start_listener(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    Router(context, services),
  ),
  port: Int,
) -> Result(Started(_), StartError) {
  let bind_interface = get_bind_interface(dream_instance)
  let bind_interface_label = format_bind_label(bind_interface)

  use Nil <- try(validate_tls_files(get_tls(dream_instance)))
  case is_in_use(bind_interface, port) {
    True -> Error(port_in_use_error(port, bind_interface_label))
    False -> {
      let configuration = build_handler(dream_instance)
      let server_with_port = build_server(dream_instance, configuration, port)

      start(server_with_port)
    }
  }
}

fn handle_unrouted_request(
  _request: ServerRequest(Connection),
) -> Response(ResponseData) {
  http_response.new(404) |> set_body(Bytes(bytes_tree.new()))
}

fn is_missing_file(path: String) -> Bool {
  is_file(path) != Ok(True)
}

fn create_missing_file_error(path: String) -> StartError {
  InitFailed("TLS file not found: " <> path)
}

fn set_bind_interface(
  dream_instance: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    router_state,
  ),
  server_with_handler,
) {
  case get_bind_interface(dream_instance) {
    Some(interface) -> mist.bind(server_with_handler, interface)
    None -> server_with_handler
  }
}
