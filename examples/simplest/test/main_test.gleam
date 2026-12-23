//// Contracts for main.

import contract_request.{make_request}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/http/response.{Text}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import main.{index}

pub fn tests() -> TestSuite {
  describe("main", [
    it("The root greets the visitor", fn() {
      // Arrange
      let request = make_request(Get, "/")

      // Act
      let actual = index(request, EmptyContext, EmptyServices).body

      // Assert
      actual
      |> should()
      |> be_equal(Text("Hello, World!"))
      |> or_fail_with("Expected The root greets the visitor")
    }),
  ])
}
