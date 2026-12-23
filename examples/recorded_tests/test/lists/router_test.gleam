//// Contracts for lists/router.

import contract_request.{make_request}
import dream/http/request.{Get}
import dream/router.{find_route} as _
import dream_test/matchers.{be_some, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import lists/router.{create_router}

pub fn tests() -> TestSuite {
  describe("lists/router", [
    it("GET /lists/7 resolves to a handler", fn() {
      // Arrange
      let request = make_request(Get, "/lists/7")

      // Act
      let actual = find_route(create_router(), request)

      // Assert
      actual
      |> should()
      |> be_some()
      |> or_fail_with("Expected GET /lists/7 resolves to a handler")
    }),
  ])
}
