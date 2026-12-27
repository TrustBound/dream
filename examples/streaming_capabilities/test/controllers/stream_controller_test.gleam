//// Contracts for controllers/stream_controller.

import contract_request.{make_request}
import controllers/stream_controller.{apply_echo}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{new}

pub fn tests() -> TestSuite {
  describe("controllers/stream_controller", [
    it("A buffered request cannot be echoed as a stream", fn() {
      // Arrange
      let app = new()
      let request = make_request(Get, "/")

      // Act
      let actual = apply_echo(request, EmptyContext, app).status

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with(
        "Expected A buffered request cannot be echoed as a stream",
      )
    }),
  ])
}
