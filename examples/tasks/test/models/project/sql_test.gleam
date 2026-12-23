//// Contracts for models/project/sql.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/list.{length}
import models/project/sql.{queries}

pub fn tests() -> TestSuite {
  describe("models/project/sql", [
    it("The schema check includes all 4 generated statements", fn() {
      // Act
      let actual = length(queries())

      // Assert
      actual
      |> should()
      |> be_equal(4)
      |> or_fail_with(
        "Expected The schema check includes all 4 generated statements",
      )
    }),
  ])
}
