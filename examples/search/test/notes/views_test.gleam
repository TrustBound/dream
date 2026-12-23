//// Contracts for notes/views.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import notes/views.{format_error_json}

pub fn tests() -> TestSuite {
  describe("notes/views", [
    it("Error messages are encoded as JSON strings", fn() {
      // Act
      let actual = format_error_json("no match")

      // Assert
      actual
      |> should()
      |> be_equal("{\"error\":\"no match\"}")
      |> or_fail_with("Expected Error messages are encoded as JSON strings")
    }),
  ])
}
