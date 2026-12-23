//// Contracts for controllers/static_controller.

import contract_request.{make_request}
import controllers/static_controller.{get_health_status}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("controllers/static_controller", [
    it("The health check succeeds without a file", fn() {
      // Arrange
      let request = make_request(Get, "/")

      // Act
      let actual =
        get_health_status(request, EmptyContext, EmptyServices).status

      // Assert
      actual
      |> should()
      |> be_equal(200)
      |> or_fail_with("Expected The health check succeeds without a file")
    }),
  ])
}
