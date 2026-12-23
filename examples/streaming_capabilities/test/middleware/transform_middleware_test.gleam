//// Contracts for middleware/transform_middleware.

import contract_request.{make_request}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/http/response.{create_empty_response}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import middleware/transform_middleware.{apply_uppercase_incoming}
import services.{new}

pub fn tests() -> TestSuite {
  describe("middleware/transform_middleware", [
    it("A buffered request reaches the next handler unchanged", fn() {
      // Arrange
      let app = new()
      let request = make_request(Get, "/")

      // Act
      let actual =
        apply_uppercase_incoming(request, EmptyContext, app, fn(received, _, _) {
          case received == request {
            True -> create_empty_response(202)
            False -> create_empty_response(500)
          }
        }).status

      // Assert
      actual
      |> should()
      |> be_equal(202)
      |> or_fail_with(
        "Expected A buffered request reaches the next handler unchanged",
      )
    }),
  ])
}
