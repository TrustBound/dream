//// Contracts for controllers/responses_controller.

import contract_request.{make_request}
import controllers/responses_controller.{moved}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("controllers/responses_controller", [
    it("The old address redirects permanently", fn() {
      // Arrange
      let request = make_request(Get, "/")

      // Act
      let actual = moved(request, EmptyContext, EmptyServices).status

      // Assert
      actual
      |> should()
      |> be_equal(301)
      |> or_fail_with("Expected The old address redirects permanently")
    }),
  ])
}
