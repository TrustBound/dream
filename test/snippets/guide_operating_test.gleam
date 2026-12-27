//// Operating guide: a test of the start error for a port that is in use

import dream/http/request.{Get}
import dream/http/response.{create_text_response}
import dream/http/status.{ok}
import dream/router.{route}
import dream/servers/mist/server.{
  type ServerHandle, bind, router, server, start_with_handle, stop,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/otp/actor.{type StartError, InitFailed}
import gleam/result.{map, try}

const port = 39_871

pub fn tests() -> TestSuite {
  describe("start_with_handle", [
    it("refuses a port that another server holds", fn() {
      // Act
      let second = second_start_error()

      // Assert
      second
      |> should
      |> be_equal(
        Error(InitFailed(
          "Port 39871 already in use on localhost. Stop the process using that port or choose a different one.",
        )),
      )
      |> or_fail_with("the second start should fail with the port")
    }),
  ])
}

fn index(_request, _context, _services) {
  create_text_response(ok, "Hello")
}

fn start() -> Result(ServerHandle, StartError) {
  server()
  |> router(
    router.router()
    |> route(method: Get, path: "/", controller: index, middleware: []),
  )
  |> bind("localhost")
  |> start_with_handle(port)
}

// Starts a server, tries a second one on the same port, and stops the first
fn second_start_error() -> Result(Nil, StartError) {
  use first <- try(start())
  let second = start()
  stop(first)
  map(second, fn(_handle) { Nil })
}
