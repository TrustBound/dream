//// Tests for dream/servers/mist/websocket module.
////
//// Each test starts a real dream server on a free port, talks to it with a
//// small WebSocket client (fixtures/websocket_client_ffi.erl), and stops the
//// server.

import dream/errors.{send_error_to_error}
import dream/http/request.{type Request, Get}
import dream/http/response.{type Response}
import dream/router.{route}
import dream/servers/mist/server.{
  type ServerHandle, bind, router, server, services, start_with_handle, stop,
}
import dream/servers/mist/websocket.{
  type Action, type Connection, type Message, type SendError, BinaryMessage,
  SendFailed, create_continuation, handle_binary_send, handle_text_send,
  start_websocket, stop_connection,
}
import dream_errors.{get_message}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/erlang/process.{
  type Selector, type Subject, new_subject, receive, send,
}
import gleam/int.{to_string}
import gleam/io.{println_error}
import gleam/option.{type Option, None}
import gleam/result.{map_error, replace_error, try}
import gleam/string.{inspect}
import glisten/socket.{Closed}

const socket_timeout_ms = 2000

// ============================================================================
// Server, router and controller
// ============================================================================

type CloseResults =
  Subject(Result(Nil, SendError))

pub fn tests() -> TestSuite {
  describe("websocket", [
    it("gives a binary frame to the handler as BinaryMessage", fn() {
      // Arrange
      let port = free_port()
      let close_results = new_subject()

      // Act
      let reply = {
        use handle <- try(start_server(port, close_results))
        let reply =
          binary_exchange(port, "/socket", <<1, 2, 3>>, socket_timeout_ms)
        stop(handle)
        reply
      }

      // Assert
      reply
      |> should()
      |> be_equal(Ok(#(2, <<1, 2, 3>>)))
      |> or_fail_with("The handler should echo the bytes in a binary frame")
    }),
    it("a text send reports a closed socket after the client went away", fn() {
      // Arrange
      let port = free_port()
      let close_results = new_subject()

      // Act
      let send_result = {
        use handle <- try(start_server(port, close_results))
        let closed = connect_and_close(port, "/socket", socket_timeout_ms)
        let send_result =
          try(closed, fn(_nil) {
            receive(close_results, socket_timeout_ms)
            |> replace_error("on_close did not run")
          })
        stop(handle)
        send_result
      }

      // Assert
      send_result
      |> should()
      |> be_equal(Ok(Error(SendFailed(Closed))))
      |> or_fail_with("A send on a closed connection should fail")
    }),
  ])
}

fn start_server(
  port: Int,
  close_results: CloseResults,
) -> Result(ServerHandle, String) {
  let started =
    server()
    |> services(close_results)
    |> router(
      router.router()
      |> route(
        method: Get,
        path: "/socket",
        controller: socket_controller,
        middleware: [],
      ),
    )
    |> bind("127.0.0.1")
    |> start_with_handle(port)

  map_error(started, fn(start_error) {
    "Failed to start server on port "
    <> to_string(port)
    <> ": "
    <> inspect(start_error)
  })
}

fn socket_controller(
  request: Request,
  _context,
  close_results: CloseResults,
) -> Response {
  start_websocket(
    request,
    dependencies: close_results,
    on_init: keep_connection,
    on_message: echo_binary,
    on_close: fn(connection, results) { send_after_close(results, connection) },
  )
}

fn keep_connection(
  _close_results: CloseResults,
  connection: Connection,
) -> #(Connection, Option(Selector(Nil))) {
  #(connection, None)
}

fn echo_binary(
  connection: Connection,
  message: Message(Nil),
  _close_results: CloseResults,
  _same_connection: Connection,
) -> Action(Connection, Nil) {
  case message {
    BinaryMessage(data) -> echo_data(data, connection)
    _ -> create_continuation(connection)
  }
}

fn echo_data(
  data: BitArray,
  connection: Connection,
) -> Action(Connection, Nil) {
  case handle_binary_send(data, connection) {
    Ok(Nil) -> create_continuation(connection)
    Error(reason) -> {
      println_error(get_message(send_error_to_error(reason)))
      stop_connection()
    }
  }
}

/// Tries to send on the connection after it closed, and gives the result
/// to the test.
fn send_after_close(
  close_results: CloseResults,
  connection: Connection,
) -> Nil {
  send(close_results, handle_text_send("bye", connection))
}

// ============================================================================
// Client
// ============================================================================

@external(erlang, "websocket_client_ffi", "binary_exchange")
fn binary_exchange(
  port: Int,
  path: String,
  data: BitArray,
  timeout_ms: Int,
) -> Result(#(Int, BitArray), String)

@external(erlang, "websocket_client_ffi", "connect_and_close")
fn connect_and_close(
  port: Int,
  path: String,
  timeout_ms: Int,
) -> Result(Nil, String)

@external(erlang, "port_ffi", "free_port")
fn free_port() -> Int
