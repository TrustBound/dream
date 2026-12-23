//// Contracts for middleware/admin_middleware.

import context.{AuthContext}
import contract_request.{make_request}
import dream/http/request.{Get}
import dream/http/response.{create_text_response}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/option.{None}
import middleware/admin_middleware.{apply_admin_middleware}
import services.{Services}

pub fn tests() -> TestSuite {
  describe("middleware/admin_middleware", [
    it("An anonymous request is refused before reaching the next handler", fn() {
      // Arrange
      let request = make_request(Get, "/")
      let context = AuthContext(request_id: "test", user: None)

      // Act
      let actual =
        apply_admin_middleware(request, context, Services, fn(_, _, _) {
          create_text_response(200, "Unexpected access")
        }).status

      // Assert
      actual
      |> should()
      |> be_equal(401)
      |> or_fail_with(
        "Expected An anonymous request is refused before reaching the next handler",
      )
    }),
  ])
}
