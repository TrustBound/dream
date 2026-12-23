//// Tests for HTTPS through dream's full server stack.
////
//// Starts a real dream server with `tls()` and a test certificate,
//// then sends requests over TLS that offer HTTP/2 or HTTP/1.1 in the TLS
//// handshake (ALPN). Each test asserts which protocol the server agreed to and
//// the exact response.

import dream/dream.{Tls, get_tls}
import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, create_text_response}
import dream/router.{route}
import dream/servers/mist/server.{
  bind, router, server, set_max_body_size, start_with_handle, stop, tls,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import fixtures/server_start.{with_server}
import gleam/dynamic.{type Dynamic}
import gleam/erlang/atom.{type Atom, create}
import gleam/option.{None, Some}
import gleam/otp/actor.{InitFailed}

pub fn tests() -> TestSuite {
  describe("tls", [
    it("agrees on HTTP/2 over TLS and answers the request", fn() {
      // Arrange
      let port = free_port()
      let #(certfile, keyfile) = write_certificate("build/test_tls")
      use handle <- with_server(port, fn() {
        server()
        |> router(tls_router())
        |> tls(certfile:, keyfile:)
        |> start_with_handle(port)
      })

      // Act
      let result = request(port, create("http2"), "/tls/hello")
      stop(handle)

      // Assert
      result
      |> should()
      |> be_equal(Ok(#(create("http2"), 200, <<"hello over tls":utf8>>)))
      |> or_fail_with("Expected an HTTP/2 response over TLS")
    }),
    it("answers HTTP/1.1 over TLS to clients that ask for it", fn() {
      // Arrange
      let port = free_port()
      let #(certfile, keyfile) = write_certificate("build/test_tls")
      use handle <- with_server(port, fn() {
        server()
        |> router(tls_router())
        |> tls(certfile:, keyfile:)
        |> start_with_handle(port)
      })

      // Act
      let result = request(port, create("http"), "/tls/hello")
      stop(handle)

      // Assert
      result
      |> should()
      |> be_equal(Ok(#(create("http"), 200, <<"hello over tls":utf8>>)))
      |> or_fail_with("Expected an HTTP/1.1 response over TLS")
    }),
    it("keeps TLS when settings are changed after tls()", fn() {
      // Arrange
      let port = free_port()
      let #(certfile, keyfile) = write_certificate("build/test_tls")
      use handle <- with_server(port, fn() {
        server()
        |> tls(certfile:, keyfile:)
        |> router(tls_router())
        |> bind("localhost")
        |> set_max_body_size(1000)
        |> start_with_handle(port)
      })

      // Act
      let result = request(port, create("http2"), "/tls/hello")
      stop(handle)

      // Assert
      result
      |> should()
      |> be_equal(Ok(#(create("http2"), 200, <<"hello over tls":utf8>>)))
      |> or_fail_with("Expected TLS to survive later settings")
    }),
    it("tls stores the certificate and key files", fn() {
      // Arrange
      let dream_instance = server()

      // Act
      let configured =
        tls(dream_instance, certfile: "cert.pem", keyfile: "key.pem")

      // Assert
      get_tls(configured)
      |> should()
      |> be_equal(Some(Tls(certfile: "cert.pem", keyfile: "key.pem")))
      |> or_fail_with("Expected the TLS files to be stored")
    }),
    it("new serves plain HTTP", fn() {
      // Arrange
      let dream_instance = server()

      // Act
      let tls = get_tls(dream_instance)

      // Assert
      tls
      |> should()
      |> be_equal(None)
      |> or_fail_with("Expected no TLS by default")
    }),
    it("start_with_handle fails when the certificate file is missing", fn() {
      // Arrange
      let port = free_port()
      let #(_certfile, keyfile) = write_certificate("build/test_tls")

      // Act
      let result =
        server()
        |> router(tls_router())
        |> tls(certfile: "build/test_tls/missing.pem", keyfile:)
        |> start_with_handle(port)

      // Assert
      result
      |> should()
      |> be_equal(
        Error(InitFailed("TLS file not found: build/test_tls/missing.pem")),
      )
      |> or_fail_with("Expected a start error for a missing certificate")
    }),
  ])
}

fn tls_router() {
  router.router()
  |> route(
    method: Get,
    path: "/tls/hello",
    controller: hello_controller,
    middleware: [],
  )
}

fn hello_controller(_request: Request, _context, _services) -> Response {
  create_text_response(200, "hello over tls")
}

fn request(
  port: Int,
  protocol: Atom,
  path: String,
) -> Result(#(Atom, Int, BitArray), Dynamic) {
  request_ffi(port, protocol, path)
}

@external(erlang, "dream_tls_test_ffi", "write_certificate")
fn write_certificate(directory: String) -> #(String, String)

@external(erlang, "dream_tls_test_ffi", "request")
fn request_ffi(
  port: Int,
  protocol: Atom,
  path: String,
) -> Result(#(Atom, Int, BitArray), Dynamic)

@external(erlang, "port_ffi", "free_port")
fn free_port() -> Int
