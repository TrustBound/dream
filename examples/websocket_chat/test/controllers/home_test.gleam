//// Contracts for controllers/home.

import contract_request.{make_request}
import controllers/home.{show}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("controllers/home", [
    it("The chat page can load before connecting", fn() {
      // Arrange
      let app = initialize()
      let request = make_request(Get, "/")

      // Act
      let actual = show(request, EmptyContext, app).status

      // Assert
      actual
      |> should()
      |> be_equal(200)
      |> or_fail_with("Expected The chat page can load before connecting")
    }),
  ])
}
