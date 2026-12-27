//// Contracts for report.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import report.{summarise}

pub fn tests() -> TestSuite {
  describe("report", [
    it("Consecutive spaces do not count as extra words", fn() {
      // Act
      let actual = summarise("alpha  beta\ngamma")

      // Assert
      actual
      |> should()
      |> be_equal("words: 3, lines: 2")
      |> or_fail_with("Expected Consecutive spaces do not count as extra words")
    }),
  ])
}
