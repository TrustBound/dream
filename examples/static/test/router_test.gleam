//// Contracts for router.

import contract_request.{make_request}
import dream/http/request.{Get}
import dream/router.{find_route} as _
import dream_test/matchers.{be_some, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import router.{create_router}

pub fn tests() -> TestSuite {
  describe("router", [
    it("GET /public/index.html resolves to a handler", fn() {
      // Arrange
      let request = make_request(Get, "/public/index.html")

      // Act
      let actual = find_route(create_router(), request)

      // Assert
      actual
      |> should()
      |> be_some()
      |> or_fail_with("Expected GET /public/index.html resolves to a handler")
    }),
  ])
}
