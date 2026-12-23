//// Contracts for controllers/visits_controller.

import contract_request.{make_request}
import controllers/visits_controller.{show}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/http/response.{Text}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("controllers/visits_controller", [
    it("The first visit starts at one", fn() {
      // Arrange
      let request = make_request(Get, "/")

      // Act
      let actual = show(request, EmptyContext, EmptyServices).body

      // Assert
      actual
      |> should()
      |> be_equal(Text("Visit number 1"))
      |> or_fail_with("Expected The first visit starts at one")
    }),
  ])
}
