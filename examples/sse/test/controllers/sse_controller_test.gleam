//// Contracts for controllers/sse_controller.

import contract_request.{make_request}
import controllers/sse_controller.{handle_events}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/http/response.{Upgrade}
import dream_test/matchers.{be_true, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("controllers/sse_controller", [
    it("The event endpoint prepares a stream upgrade", fn() {
      // Arrange
      let app = initialize()
      let request = make_request(Get, "/")

      // Act
      let actual = handle_events(request, EmptyContext, app).body |> is_upgrade

      // Assert
      actual
      |> should()
      |> be_true()
      |> or_fail_with("Expected The event endpoint prepares a stream upgrade")
    }),
  ])
}

fn is_upgrade(body) -> Bool {
  case body {
    Upgrade(_) -> True
    _ -> False
  }
}
