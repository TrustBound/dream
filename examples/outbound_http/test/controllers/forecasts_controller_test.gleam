//// Contracts for controllers/forecasts_controller.

import contract_request.{make_request}
import controllers/forecasts_controller.{show}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize_services}

pub fn tests() -> TestSuite {
  describe("controllers/forecasts_controller", [
    it("No upstream request is made without a city", fn() {
      // Arrange
      let app = initialize_services()
      let request = make_request(Get, "/")

      // Act
      let actual = show(request, EmptyContext, app).status

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with("Expected No upstream request is made without a city")
    }),
  ])
}
