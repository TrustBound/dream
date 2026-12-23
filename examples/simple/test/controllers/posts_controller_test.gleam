//// Contracts for controllers/posts_controller.

import contract_request.{make_request}
import controllers/posts_controller.{index}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("controllers/posts_controller", [
    it("The posts index succeeds without credentials", fn() {
      // Arrange
      let request = make_request(Get, "/")

      // Act
      let actual = index(request, EmptyContext, EmptyServices).status

      // Assert
      actual
      |> should()
      |> be_equal(200)
      |> or_fail_with("Expected The posts index succeeds without credentials")
    }),
  ])
}
