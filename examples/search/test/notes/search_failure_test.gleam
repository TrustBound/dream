//// Contracts for notes/search_failure.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import notes/search_failure.{create_unexpected_answer_response}

pub fn tests() -> TestSuite {
  describe("notes/search_failure", [
    it("An unreadable upstream reply maps to bad gateway", fn() {
      // Act
      let actual = create_unexpected_answer_response("Not JSON").status

      // Assert
      actual
      |> should()
      |> be_equal(502)
      |> or_fail_with(
        "Expected An unreadable upstream reply maps to bad gateway",
      )
    }),
  ])
}
