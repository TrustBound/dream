//// Contracts for controllers/stream_controller.

import contract_request.{make_request}
import controllers/stream_controller.{index}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("controllers/stream_controller", [
    it("The streaming index is available before any upstream call", fn() {
      // Arrange
      let request = make_request(Get, "/")

      // Act
      let actual = index(request, EmptyContext, EmptyServices).status

      // Assert
      actual
      |> should()
      |> be_equal(200)
      |> or_fail_with(
        "Expected The streaming index is available before any upstream call",
      )
    }),
  ])
}
