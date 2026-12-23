//// Tests for HTTP/2 over cleartext (h2c) through dream's full server stack.
////
//// Starts a real dream server with routes, makes h2c requests via
//// dream_http_client with Http2Only, and asserts correct responses through
//// the complete pipeline: router dispatch, controller execution, response
//// conversion, and mist HTTP/2 frame handling.

import dream/http/error.{get_error_message}
import dream/http/request.{
  type Request, Get, InvalidUtf8, MalformedBody, Post, ReadFailed,
}
import dream/http/response.{
  type Response, create_json_response, create_text_response,
}
import dream/router.{route}
import dream/servers/mist/server.{
  type ServerHandle, router, server, start_with_handle, stop,
}
import dream_http_client/client.{
  type ClientRequest, type HttpResponse, type SendError, Header, Http2Only,
  HttpResponse, ResponseError, body_text, host, method, new, protocols, scheme,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/types.{type AssertionResult, AssertionFailed, AssertionFailure}
import dream_test/unit.{describe, it}
import gleam/erlang/process.{new_subject, receive, spawn_unlinked}
import gleam/http.{Http}
import gleam/list.{any, map}
import gleam/option.{None}
import gleam/result
import gleam/string.{contains, inspect, lowercase}

// ============================================================================
// Tests
// ============================================================================

pub fn tests() -> TestSuite {
  describe("h2c", [
    it("GET returns correct body over h2c", fn() {
      // Arrange
      let port = free_port()
      use handle <- with_h2c_server(port)

      // Act
      let result =
        h2c_request("/h2c/hello", port)
        |> client.send()

      stop(handle)
      let actual = result.map(result, get_reply)
      // Assert
      actual
      |> should()
      |> be_equal(Ok(#(200, <<"hello from dream over h2c":utf8>>)))
      |> or_fail_with("GET returns correct body over h2c")
    }),
    it("path params work over h2c", fn() {
      // Arrange
      let port = free_port()
      use handle <- with_h2c_server(port)

      // Act
      let result =
        h2c_request("/h2c/echo/test-value", port)
        |> client.send()

      stop(handle)
      let actual = result.map(result, get_reply)
      // Assert
      actual
      |> should()
      |> be_equal(Ok(#(200, <<"test-value":utf8>>)))
      |> or_fail_with("path params work over h2c")
    }),
    it("JSON response has correct content-type over h2c", fn() {
      // Arrange
      let port = free_port()
      use handle <- with_h2c_server(port)

      // Act
      let result =
        h2c_request("/h2c/json", port)
        |> client.send()

      stop(handle)
      let actual = result.map(result, get_json_reply)
      // Assert
      actual
      |> should()
      |> be_equal(Ok(#(200, True, True)))
      |> or_fail_with("JSON response has correct content-type over h2c")
    }),
    it("404 for unknown route over h2c", fn() {
      // Arrange
      let port = free_port()
      use handle <- with_h2c_server(port)

      // Act
      let result =
        h2c_request("/h2c/nonexistent", port)
        |> client.send()

      stop(handle)
      let actual = get_response_error_status(result)
      // Assert
      actual
      |> should()
      |> be_equal(Ok(404))
      |> or_fail_with("404 for unknown route over h2c")
    }),
    it("POST with body echoes back over h2c", fn() {
      // Arrange
      let port = free_port()
      use handle <- with_h2c_server(port)

      let payload = "h2c-test-payload"
      // Act
      let result =
        h2c_request("/h2c/echo-body", port)
        |> method(http.Post)
        |> client.body(payload)
        |> client.send()

      stop(handle)
      let actual = result.map(result, get_reply)
      // Assert
      actual
      |> should()
      |> be_equal(Ok(#(200, <<payload:utf8>>)))
      |> or_fail_with("POST with body echoes back over h2c")
    }),
    it("concurrent requests succeed over h2c", fn() {
      // Arrange
      let port = free_port()
      use handle <- with_h2c_server(port)

      let expected = Ok(Ok(#(200, <<"hello from dream over h2c":utf8>>)))
      let subject1 = new_subject()
      let subject2 = new_subject()
      let subject3 = new_subject()

      // Act
      let _pid1 =
        spawn_unlinked(fn() {
          let result =
            h2c_request("/h2c/hello", port)
            |> client.send()
          process.send(subject1, result)
        })

      let _pid2 =
        spawn_unlinked(fn() {
          let result =
            h2c_request("/h2c/hello", port)
            |> client.send()
          process.send(subject2, result)
        })

      let _pid3 =
        spawn_unlinked(fn() {
          let result =
            h2c_request("/h2c/hello", port)
            |> client.send()
          process.send(subject3, result)
        })

      let r1 = receive(subject1, 10_000)
      let r2 = receive(subject2, 10_000)
      let r3 = receive(subject3, 10_000)

      stop(handle)
      let actual = [r1, r2, r3] |> map(get_concurrent_reply)
      // Assert
      actual
      |> should()
      |> be_equal([expected, expected, expected])
      |> or_fail_with("concurrent requests succeed over h2c")
    }),
  ])
}

// ============================================================================
// Helpers
// ============================================================================

fn h2c_request(path: String, port: Int) -> ClientRequest {
  new()
  |> method(http.Get)
  |> scheme(Http)
  |> host("localhost")
  |> client.port(port)
  |> client.path(path)
  |> protocols(Http2Only)
}

fn h2c_router() {
  router.router()
  |> route(
    method: Get,
    path: "/h2c/hello",
    controller: hello_controller,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/h2c/echo/:value",
    controller: echo_controller,
    middleware: [],
  )
  |> route(
    method: Get,
    path: "/h2c/json",
    controller: json_controller,
    middleware: [],
  )
  |> route(
    method: Post,
    path: "/h2c/echo-body",
    controller: echo_body_controller,
    middleware: [],
  )
}

fn hello_controller(_request: Request, _context, _services) -> Response {
  create_text_response(200, "hello from dream over h2c")
}

fn echo_controller(request: Request, _context, _services) -> Response {
  case request.get_param(request, "value") {
    Ok(param) -> create_text_response(200, param.value)
    Error(reason) -> create_text_response(400, get_error_message(reason))
  }
}

fn json_controller(_request: Request, _context, _services) -> Response {
  create_json_response(200, "{\"greeting\":\"hello from dream over h2c\"}")
}

fn echo_body_controller(request: Request, _context, _services) -> Response {
  case request.get_body_as_string(request) {
    Ok(body) -> create_text_response(200, body)
    Error(InvalidUtf8) | Error(ReadFailed(MalformedBody)) ->
      create_text_response(400, "Request body is not text")
  }
}

fn with_h2c_server(
  port: Int,
  test_fn: fn(ServerHandle) -> Result(AssertionResult, String),
) -> Result(AssertionResult, String) {
  let result =
    server()
    |> router(h2c_router())
    |> start_with_handle(port)

  case result {
    Ok(handle) -> test_fn(handle)
    Error(start_error) ->
      assertion_failed(
        "with_h2c_server",
        "Failed to start server on port "
          <> inspect(port)
          <> ": "
          <> inspect(start_error),
      )
  }
}

fn assertion_failed(
  operator: String,
  message: String,
) -> Result(AssertionResult, String) {
  Ok(
    AssertionFailed(AssertionFailure(
      operator: operator,
      message: message,
      payload: None,
    )),
  )
}

@external(erlang, "port_ffi", "free_port")
fn free_port() -> Int

// The response body is bytes. A body that is not text contains no text.
fn body_contains(response: HttpResponse, text: String) -> Bool {
  body_text(response)
  |> result.map(contains(_, text))
  |> result.unwrap(False)
}

fn get_reply(response: HttpResponse) -> #(Int, BitArray) {
  #(response.status, response.body)
}

fn get_json_reply(response: HttpResponse) -> #(Int, Bool, Bool) {
  #(
    response.status,
    body_contains(response, "\"greeting\""),
    any(response.headers, is_json_header),
  )
}

fn is_json_header(header: client.Header) -> Bool {
  let Header(name, value) = header
  lowercase(name) == "content-type" && contains(value, "application/json")
}

fn get_response_error_status(
  result: Result(HttpResponse, SendError),
) -> Result(Int, String) {
  case result {
    Error(ResponseError(response: HttpResponse(status:, ..))) -> Ok(status)
    other -> Error(inspect(other))
  }
}

fn get_concurrent_reply(item: Result(Result(HttpResponse, SendError), Nil)) {
  result.map(item, result.map(_, get_reply))
}
