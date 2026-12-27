//// Contracts for models/tag/sql.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/list.{length}
import models/tag/sql.{queries}

pub fn tests() -> TestSuite {
  describe("models/tag/sql", [
    it("The schema check includes all 5 generated statements", fn() {
      // Act
      let actual = length(queries())

      // Assert
      actual
      |> should()
      |> be_equal(5)
      |> or_fail_with(
        "Expected The schema check includes all 5 generated statements",
      )
    }),
  ])
}
