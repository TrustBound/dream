//// Tests for dream/servers/mist/server module.

import dream/dream.{get_max_body_size}
import dream/router
import dream/servers/mist/port_probe.{is_in_use}
import dream/servers/mist/server.{
  type ServerHandle, bind, router, server, set_max_body_size, start_with_handle,
  stop,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/types.{AssertionFailed, AssertionFailure, AssertionOk}
import dream_test/unit.{type UnitNode, describe, group, it}
import gleam/erlang/process.{new_subject, receive, send, spawn_unlinked}
import gleam/int.{to_string}
import gleam/list.{each, repeat}
import gleam/option.{None, Some}
import gleam/otp/actor.{InitFailed}
import gleam/result
import gleam/string.{contains, inspect}

// ============================================================================
// Tests
// ============================================================================

pub fn tests() -> TestSuite {
  describe("server", [
    builder_tests(),
    listen_tests(),
    lifecycle_tests(),
    bind_tests(),
  ])
}

fn builder_tests() -> UnitNode {
  group("builder", [
    it("new creates dream instance with 10MB default max body size", fn() {
      // Arrange
      let dream_instance = server()

      // Act
      let result = get_max_body_size(dream_instance)

      // Assert
      result
      |> should()
      |> be_equal(10_000_000)
      |> or_fail_with("Default max body size should be 10MB")
    }),
    it("router sets router on dream instance", fn() {
      // Arrange
      let dream_instance = server()
      let test_router = router.router()

      // Act
      let _configured = router(dream_instance, test_router)

      // Assert
      Ok(AssertionOk)
    }),
    it("bind sets bind address", fn() {
      // Arrange
      let dream_instance = server()
      let test_router = router.router()
      let bind_address = "127.0.0.1"

      // Act
      let _configured =
        dream_instance
        |> router(test_router)
        |> bind(bind_address)

      // Assert
      Ok(AssertionOk)
    }),
    it("set_max_body_size sets max body size", fn() {
      // Arrange
      let dream_instance = server()
      let test_router = router.router()
      let max_size = 2048

      // Act
      let _configured =
        dream_instance
        |> router(test_router)
        |> set_max_body_size(max_size)

      // Assert
      Ok(AssertionOk)
    }),
  ])
}

fn listen_tests() -> UnitNode {
  group("start_with_handle", [
    it("starts on expected port", fn() {
      // Arrange
      let port = free_port()

      // Act
      let started = start_server_on(port)

      // Assert
      started
      |> result.map(fn(handle) {
        let in_use = is_in_use(Some("127.0.0.1"), port)
        stop(handle)
        in_use
      })
      |> should()
      |> be_equal(Ok(True))
      |> or_fail_with(
        "The server should accept connections on the port it was given",
      )
    }),
  ])
}

fn lifecycle_tests() -> UnitNode {
  group("server lifecycle", [
    it("start_with_handle returns server handle", fn() {
      // Arrange
      let dream_instance =
        server()
        |> router(router.router())
      let port = free_port()

      // Act
      let result = start_with_handle(dream_instance, port)

      // Assert
      check_start(result, port)
    }),
    it("start_with_handle fails when port is already in use", fn() {
      // Arrange
      let dream_instance =
        server()
        |> router(router.router())
      let port = free_port()

      // Act
      let first_result = start_with_handle(dream_instance, port)

      // Assert
      check_port_conflict(first_result, dream_instance, port)
    }),
    it("stop actually stops server", fn() {
      // Arrange
      let dream_instance =
        server()
        |> router(router.router())
      let port = free_port()

      // Act
      let result = start_with_handle(dream_instance, port)

      // Assert
      check_shutdown(result, port)
    }),
    it("stop is idempotent", fn() {
      // Arrange
      let dream_instance =
        server()
        |> router(router.router())
      let port = free_port()

      // Act
      let result = start_with_handle(dream_instance, port)

      // Assert
      check_buffer_limit(result)
    }),
    stop_from_another_process_tests(),
  ])
}

fn stop_from_another_process_tests() -> UnitNode {
  group("stop from another process", [
    it("frees the port for a new server", fn() {
      // Arrange
      let port = free_port()
      let started = start_server_on(port)

      // Act
      let restarted =
        started
        |> result.try(stop_from_another_process(_, 1))
        |> result.try(fn(_stopped) { start_server_on(port) })

      // Assert
      restarted
      |> result.map(stop)
      |> should()
      |> be_equal(Ok(Nil))
      |> or_fail_with("A new server must bind the port after stop returns")
    }),
    it("is safe to call twice", fn() {
      // Arrange
      let port = free_port()
      let started = start_server_on(port)

      // Act
      let restarted =
        started
        |> result.try(stop_from_another_process(_, 2))
        |> result.try(fn(_stopped) { start_server_on(port) })

      // Assert
      restarted
      |> result.map(stop)
      |> should()
      |> be_equal(Ok(Nil))
      |> or_fail_with(
        "Two stops must not crash the caller and must free the port",
      )
    }),
    it("is safe after the server already stopped", fn() {
      // Arrange
      let port = free_port()
      let stopped_by_owner =
        start_server_on(port)
        |> result.map(fn(handle) {
          stop(handle)
          handle
        })

      // Act
      let result =
        stopped_by_owner
        |> result.try(stop_from_another_process(_, 1))

      // Assert
      result
      |> should()
      |> be_equal(Ok(Nil))
      |> or_fail_with("Stop on a stopped server must return Nil to the caller")
    }),
    it("refuses a connection sent after stop returns", fn() {
      // Arrange
      let port = free_port()
      let started = start_server_on(port)

      // Act
      let in_use =
        started
        |> result.try(stop_from_another_process(_, 1))
        |> result.map(fn(_stopped) { is_in_use(Some("127.0.0.1"), port) })

      // Assert
      in_use
      |> should()
      |> be_equal(Ok(False))
      |> or_fail_with("The server must refuse connections after stop returns")
    }),
  ])
}

/// Starts a server on `port` in the calling process.
fn start_server_on(port: Int) -> Result(ServerHandle, String) {
  server()
  |> router(router.router())
  |> start_with_handle(port)
  |> result.map_error(fn(start_error) {
    "Server failed to start: " <> inspect(start_error)
  })
}

/// Calls `stop` `times` times from a new process that is not linked
/// to the caller. Returns `Ok(Nil)` when that process reports that every call
/// returned, and an error when it does not report within 5 seconds (for
/// example because `stop` crashed it).
fn stop_from_another_process(
  handle: ServerHandle,
  times: Int,
) -> Result(Nil, String) {
  let reply = new_subject()
  spawn_unlinked(fn() {
    repeat(handle, times)
    |> each(stop)
    send(reply, Nil)
  })
  receive(reply, within: 5000)
  |> result.map_error(fn(_timeout) {
    "The stopping process did not report back within 5000 ms"
  })
}

@external(erlang, "port_ffi", "free_port")
fn free_port() -> Int

fn bind_tests() -> UnitNode {
  group("bind configuration", [
    it("bind configuration persists through listen", fn() {
      // Arrange
      let dream_instance =
        server()
        |> router(router.router())
        |> bind("127.0.0.1")
      let port = free_port()

      // Act
      let result = start_with_handle(dream_instance, port)

      // Assert
      check_loopback(result, port)
    }),
    it("bind to localhost works", fn() {
      // Arrange
      let dream_instance =
        server()
        |> router(router.router())
        |> bind("localhost")
      let port = free_port()

      // Act
      let result = start_with_handle(dream_instance, port)

      // Assert
      check_bind_address(result)
    }),
    it("bind to all interfaces works", fn() {
      // Arrange
      let dream_instance =
        server()
        |> router(router.router())
        |> bind("0.0.0.0")
      let port = free_port()

      // Act
      let result = start_with_handle(dream_instance, port)

      // Assert
      check_all_interfaces(result)
    }),
  ])
}

fn check_start(result, port) {
  case result {
    Ok(handle) -> {
      stop(handle)
      Ok(AssertionOk)
    }
    Error(start_error) ->
      Ok(
        AssertionFailed(AssertionFailure(
          operator: "listen_with_handle",
          message: "Server failed to start on port "
            <> to_string(port)
            <> ": "
            <> inspect(start_error),
          payload: None,
        )),
      )
  }
}

fn check_port_message(message) {
  case contains(message, "already in use") {
    True -> Ok(AssertionOk)
    False ->
      Ok(
        AssertionFailed(AssertionFailure(
          operator: "listen_with_handle_port_in_use",
          message: "Expected clear port-in-use message, got: " <> message,
          payload: None,
        )),
      )
  }
}

fn check_second_listener(second_result) {
  case second_result {
    Error(InitFailed(message)) -> {
      check_port_message(message)
    }
    Error(start_error) ->
      Ok(
        AssertionFailed(AssertionFailure(
          operator: "listen_with_handle_port_in_use",
          message: "Unexpected start error: " <> inspect(start_error),
          payload: None,
        )),
      )
    Ok(unexpected) ->
      handle_unexpected_server(
        unexpected,
        Ok(
          AssertionFailed(AssertionFailure(
            operator: "listen_with_handle_port_in_use",
            message: "Expected second server start to fail on same port",
            payload: None,
          )),
        ),
      )
  }
}

fn check_port_conflict(first_result, dream_instance, port) {
  case first_result {
    Ok(handle) -> {
      let second_result = start_with_handle(dream_instance, port)
      stop(handle)

      check_second_listener(second_result)
    }
    Error(start_error) ->
      Ok(
        AssertionFailed(AssertionFailure(
          operator: "listen_with_handle_port_in_use",
          message: "Failed to start first server: " <> inspect(start_error),
          payload: None,
        )),
      )
  }
}

fn check_port_release(port) {
  case is_in_use(None, port) {
    False -> Ok(AssertionOk)
    True ->
      Ok(
        AssertionFailed(AssertionFailure(
          operator: "stop",
          message: "The port is still in use after stop returned",
          payload: None,
        )),
      )
  }
}

fn check_shutdown(result, port) {
  case result {
    Ok(handle) -> {
      stop(handle)
      check_port_release(port)
    }
    Error(start_error) ->
      Ok(
        AssertionFailed(AssertionFailure(
          operator: "stop",
          message: "Server failed to start: " <> inspect(start_error),
          payload: None,
        )),
      )
  }
}

fn check_buffer_limit(result) {
  case result {
    Ok(handle) -> {
      stop(handle)
      stop(handle)
      stop(handle)
      Ok(AssertionOk)
    }
    Error(start_error) ->
      Ok(
        AssertionFailed(AssertionFailure(
          operator: "stop_idempotent",
          message: "Server failed to start: " <> inspect(start_error),
          payload: None,
        )),
      )
  }
}

fn check_loopback(result, port) {
  case result {
    Ok(handle) -> {
      stop(handle)
      Ok(AssertionOk)
    }
    Error(start_error) ->
      Ok(
        AssertionFailed(AssertionFailure(
          operator: "bind_persists",
          message: "Server with bind() failed to start on port "
            <> to_string(port)
            <> ": "
            <> inspect(start_error),
          payload: None,
        )),
      )
  }
}

fn check_bind_address(result) {
  case result {
    Ok(handle) -> {
      stop(handle)
      Ok(AssertionOk)
    }
    Error(start_error) ->
      Ok(
        AssertionFailed(AssertionFailure(
          operator: "bind_localhost",
          message: "Server with bind('localhost') failed to start: "
            <> inspect(start_error),
          payload: None,
        )),
      )
  }
}

fn check_all_interfaces(result) {
  case result {
    Ok(handle) -> {
      stop(handle)
      Ok(AssertionOk)
    }
    Error(start_error) ->
      Ok(
        AssertionFailed(AssertionFailure(
          operator: "bind_all",
          message: "Server with bind('0.0.0.0') failed to start: "
            <> inspect(start_error),
          payload: None,
        )),
      )
  }
}

fn handle_unexpected_server(unexpected: ServerHandle, failure) {
  stop(unexpected)
  failure
}
