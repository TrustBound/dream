//// Tests for the order of the server builder calls.
////
//// `context()` and `services()` come before `router.router()`, and `listen()` needs a
//// router. The compiler enforces that order, so these tests show that the
//// right order builds and serves, and that the settings that do not depend on
//// the order (`bind`, `max_body_size`, `tls`) work before and after `router.router()`.

import dream/dream.{
  type Dream, NoRouter, Tls, get_bind_interface, get_max_body_size, get_router,
  get_services, get_tls,
}
import dream/http/request.{Get}
import dream/http/response.{create_text_response}
import dream/http/status.{ok}
import dream/router.{type Router, route}
import dream/servers/mist/server.{
  bind, context, router, server, services, set_max_body_size, start_with_handle,
  stop, tls,
}
import dream_http_client/client.{
  type HttpResponse, body_text, host, method, new, path, scheme, send,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{type UnitNode, describe, group, it}
import gleam/http.{Http}
import gleam/option.{Some}
import gleam/result
import gleam/string.{inspect}
import mist.{type Builder, type Connection, type ResponseData}

pub type OrderContext {
  OrderContext(name: String)
}

pub type OrderServices {
  OrderServices(greeting: String)
}

pub fn tests() -> TestSuite {
  describe("builder order", [
    right_order_tests(),
    settings_before_router_tests(),
    settings_after_router_tests(),
    settings_through_context_tests(),
  ])
}

fn right_order_tests() -> UnitNode {
  group("context, services, router, then listen", [
    it("serves a request with a router that ignores the context", fn() {
      // Arrange
      let port = free_port()
      let app =
        server()
        |> context(OrderContext(name: "order"))
        |> services(OrderServices(greeting: "hello"))
        |> router(generic_router())

      // Act
      let result = serve_one_request(app, port)

      // Assert
      result
      |> should()
      |> be_equal(Ok(#(200, "Served in order")))
      |> or_fail_with("The app should serve the request on the given port")
    }),
    it("serves a request with a router typed by the context", fn() {
      // Arrange
      let port = free_port()
      let app =
        server()
        |> context(OrderContext(name: "typed"))
        |> services(OrderServices(greeting: "hello"))
        |> router(typed_router())

      // Act
      let result = serve_one_request(app, port)

      // Assert
      result
      |> should()
      |> be_equal(Ok(#(200, "typed: hello")))
      |> or_fail_with("The controller should get the context and services")
    }),
    it("get_router returns the router given to router.router()", fn() {
      // Arrange
      let the_router = generic_router()

      // Act
      let app =
        server()
        |> context(OrderContext(name: "order"))
        |> router(the_router)

      // Assert
      get_router(app)
      |> should()
      |> be_equal(the_router)
      |> or_fail_with("The app should hold the router it was given")
    }),
    it("get_services returns the services given to services()", fn() {
      // Arrange
      let app =
        server()
        |> services(OrderServices(greeting: "hello"))
        |> router(generic_router())

      // Act
      let services = get_services(app)

      // Assert
      services
      |> should()
      |> be_equal(OrderServices(greeting: "hello"))
      |> or_fail_with("The app should hold the services it was given")
    }),
    it("get_router returns NoRouter before router.router()", fn() {
      // Arrange
      let app = server()

      // Act
      let router_state = get_router(app)

      // Assert
      router_state
      |> should()
      |> be_equal(NoRouter)
      |> or_fail_with("A new app should have no router")
    }),
  ])
}

fn settings_before_router_tests() -> UnitNode {
  group("settings before router.router()", [
    it("bind before router.router() keeps the interface", fn() {
      // Arrange
      let app =
        server()
        |> bind("127.0.0.1")

      // Act
      let configured = router(app, generic_router())

      // Assert
      get_bind_interface(configured)
      |> should()
      |> be_equal(Some("127.0.0.1"))
      |> or_fail_with("router.router() should keep the bind interface")
    }),
    it("set_max_body_size before router.router() keeps the size", fn() {
      // Arrange
      let app =
        server()
        |> set_max_body_size(2048)

      // Act
      let configured = router(app, generic_router())

      // Assert
      get_max_body_size(configured)
      |> should()
      |> be_equal(2048)
      |> or_fail_with("router.router() should keep the max body size")
    }),
    it("tls before router.router() keeps the certificate and key", fn() {
      // Arrange
      let app =
        server()
        |> tls(certfile: "cert.pem", keyfile: "key.pem")

      // Act
      let configured = router(app, generic_router())

      // Assert
      get_tls(configured)
      |> should()
      |> be_equal(Some(Tls(certfile: "cert.pem", keyfile: "key.pem")))
      |> or_fail_with("router.router() should keep the TLS files")
    }),
  ])
}

fn settings_after_router_tests() -> UnitNode {
  group("settings after router.router()", [
    it("bind after router.router() sets the interface", fn() {
      // Arrange
      let app =
        server()
        |> router(generic_router())

      // Act
      let configured = bind(app, "127.0.0.1")

      // Assert
      get_bind_interface(configured)
      |> should()
      |> be_equal(Some("127.0.0.1"))
      |> or_fail_with("bind() should set the interface after router.router()")
    }),
    it("bind after router.router() keeps the router", fn() {
      // Arrange
      let the_router = generic_router()
      let app =
        server()
        |> router(the_router)

      // Act
      let configured = bind(app, "127.0.0.1")

      // Assert
      get_router(configured)
      |> should()
      |> be_equal(the_router)
      |> or_fail_with("bind() should keep the router")
    }),
    it("set_max_body_size after router.router() sets the size", fn() {
      // Arrange
      let app =
        server()
        |> router(generic_router())

      // Act
      let configured = set_max_body_size(app, 2048)

      // Assert
      get_max_body_size(configured)
      |> should()
      |> be_equal(2048)
      |> or_fail_with(
        "max_body_size() should set the size after router.router()",
      )
    }),
    it("tls after router.router() sets the certificate and key", fn() {
      // Arrange
      let app =
        server()
        |> router(generic_router())

      // Act
      let configured = tls(app, certfile: "cert.pem", keyfile: "key.pem")

      // Assert
      get_tls(configured)
      |> should()
      |> be_equal(Some(Tls(certfile: "cert.pem", keyfile: "key.pem")))
      |> or_fail_with("tls() should set the TLS files after router.router()")
    }),
    it(
      "a server with bind and max_body_size after router.router() serves",
      fn() {
        // Arrange
        let port = free_port()
        let app =
          server()
          |> context(OrderContext(name: "order"))
          |> router(generic_router())
          |> bind("127.0.0.1")
          |> set_max_body_size(2048)

        // Act
        let result = serve_one_request(app, port)

        // Assert
        result
        |> should()
        |> be_equal(Ok(#(200, "Served in order")))
        |> or_fail_with(
          "The app should serve with settings after router.router()",
        )
      },
    ),
  ])
}

fn settings_through_context_tests() -> UnitNode {
  group("settings through context() and services()", [
    it("context() keeps the bind interface set before it", fn() {
      // Arrange
      let app =
        server()
        |> bind("127.0.0.1")

      // Act
      let configured = context(app, OrderContext(name: "order"))

      // Assert
      get_bind_interface(configured)
      |> should()
      |> be_equal(Some("127.0.0.1"))
      |> or_fail_with("context() should keep the bind interface")
    }),
    it("services() keeps the max body size set before it", fn() {
      // Arrange
      let app =
        server()
        |> set_max_body_size(2048)

      // Act
      let configured = services(app, OrderServices(greeting: "hello"))

      // Assert
      get_max_body_size(configured)
      |> should()
      |> be_equal(2048)
      |> or_fail_with("services() should keep the max body size")
    }),
    it("context() keeps the TLS files set before it", fn() {
      // Arrange
      let app =
        server()
        |> tls(certfile: "cert.pem", keyfile: "key.pem")

      // Act
      let configured = context(app, OrderContext(name: "order"))

      // Assert
      get_tls(configured)
      |> should()
      |> be_equal(Some(Tls(certfile: "cert.pem", keyfile: "key.pem")))
      |> or_fail_with("context() should keep the TLS files")
    }),
  ])
}

// ============================================================================
// Helpers
// ============================================================================

fn order_controller(_request, _context, _services) {
  create_text_response(ok, "Served in order")
}

fn typed_controller(_request, context: OrderContext, services: OrderServices) {
  create_text_response(ok, context.name <> ": " <> services.greeting)
}

/// A router whose controller ignores the context and services types, so its
/// type is generic.
fn generic_router() -> Router(context, services) {
  router.router()
  |> route(method: Get, path: "/", controller: order_controller, middleware: [])
}

fn typed_router() -> Router(OrderContext, OrderServices) {
  router.router()
  |> route(method: Get, path: "/", controller: typed_controller, middleware: [])
}

/// Starts the app on `port`, sends `GET /`, stops the app, and returns the
/// status and body of the response.
fn serve_one_request(
  app: Dream(
    Builder(Connection, ResponseData),
    context,
    services,
    Router(context, services),
  ),
  port: Int,
) -> Result(#(Int, String), String) {
  use handle <- result.try(
    start_with_handle(app, port)
    |> result.map_error(fn(start_error) {
      "Server failed to start: " <> inspect(start_error)
    }),
  )
  let response = get_root(port)
  stop(handle)
  response
}

fn get_root(port: Int) -> Result(#(Int, String), String) {
  new()
  |> method(http.Get)
  |> scheme(Http)
  |> host("localhost")
  |> client.port(port)
  |> path("/")
  |> send()
  |> result.map_error(fn(send_error) {
    "Request failed: " <> inspect(send_error)
  })
  |> result.try(status_and_text)
}

// The response body is bytes. These tests compare it as text.
fn status_and_text(response: HttpResponse) -> Result(#(Int, String), String) {
  body_text(response)
  |> result.map(fn(text) { #(response.status, text) })
  |> result.replace_error("The response body is not text")
}

@external(erlang, "port_ffi", "free_port")
fn free_port() -> Int
