//// Contracts for controllers/request_data_controller.

import contract_request.{make_request}
import controllers/request_data_controller.{show_user}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("controllers/request_data_controller", [
    it("The user route rejects a missing identifier", fn() {
      // Arrange
      let request = make_request(Get, "/")

      // Act
      let actual = show_user(request, EmptyContext, EmptyServices).status

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with("Expected The user route rejects a missing identifier")
    }),
  ])
}
