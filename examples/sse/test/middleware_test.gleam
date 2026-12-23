//// Contracts for middleware.

import contract_request.{make_request}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/http/response.{create_empty_response}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import middleware.{authorize_request}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("middleware", [
    it("The protected stream refuses unauthorized callers", fn() {
      // Arrange
      let app = initialize()
      let request = make_request(Get, "/")

      // Act
      let actual =
        authorize_request(request, EmptyContext, app, fn(_, _, _) {
          create_empty_response(200)
        }).status

      // Assert
      actual
      |> should()
      |> be_equal(401)
      |> or_fail_with(
        "Expected The protected stream refuses unauthorized callers",
      )
    }),
  ])
}
