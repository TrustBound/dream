//// Contracts for views/post_view.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import views/post_view.{format_error}

pub fn tests() -> TestSuite {
  describe("views/post_view", [
    it("The failure view includes the reason", fn() {
      // Act
      let actual = format_error("No such post")

      // Assert
      actual
      |> should()
      |> be_equal("Error: No such post")
      |> or_fail_with("Expected The failure view includes the reason")
    }),
  ])
}
