//// Contracts for router.

import contract_request.{make_request}
import dream/http/request.{Get}
import dream/router.{find_route} as _
import dream_test/matchers.{be_some, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import router.{create}

pub fn tests() -> TestSuite {
  describe("router", [
    it("GET /download resolves to a handler", fn() {
      // Arrange
      let request = make_request(Get, "/download")

      // Act
      let actual = find_route(create(), request)

      // Assert
      actual
      |> should()
      |> be_some()
      |> or_fail_with("Expected GET /download resolves to a handler")
    }),
  ])
}
