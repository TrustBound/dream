//// Contracts for context.

import context.{new}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("context", [
    it("The first request has no inherited identifier", fn() {
      // Act
      let actual = new().request_id

      // Assert
      actual
      |> should()
      |> be_equal("")
      |> or_fail_with("Expected The first request has no inherited identifier")
    }),
  ])
}
