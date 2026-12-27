//// Contracts for controllers/static_controller.

import contract_request.{make_request}
import controllers/static_controller.{handle_assets}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("controllers/static_controller", [
    it("A request without an asset path is rejected", fn() {
      // Arrange
      let app = initialize()
      let request = make_request(Get, "/")

      // Act
      let actual = handle_assets(request, EmptyContext, app).status

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with("Expected A request without an asset path is rejected")
    }),
  ])
}
