//// Contracts for views/stream_view.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import views/stream_view.{format_error}

pub fn tests() -> TestSuite {
  describe("views/stream_view", [
    it("The error page explains an upstream failure", fn() {
      // Act
      let actual = format_error("Connection closed")

      // Assert
      actual
      |> should()
      |> be_equal("Error: Connection closed")
      |> or_fail_with("Expected The error page explains an upstream failure")
    }),
  ])
}
