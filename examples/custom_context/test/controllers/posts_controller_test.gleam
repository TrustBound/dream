//// Contracts for controllers/posts_controller.

import context.{AuthContext}
import contract_request.{make_request}
import controllers/posts_controller.{index}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/option.{None}
import services.{Services}

pub fn tests() -> TestSuite {
  describe("controllers/posts_controller", [
    it("Anonymous visitors can read the posts index", fn() {
      // Arrange
      let request = make_request(Get, "/")
      let context = AuthContext(request_id: "test", user: None)

      // Act
      let actual = index(request, context, Services).status

      // Assert
      actual
      |> should()
      |> be_equal(200)
      |> or_fail_with("Expected Anonymous visitors can read the posts index")
    }),
  ])
}
