//// Contracts for views/errors.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import views/errors.{conflict}

pub fn tests() -> TestSuite {
  describe("views/errors", [
    it("A conflicting write returns HTTP 409", fn() {
      // Act
      let actual = conflict("Already exists").status

      // Assert
      actual
      |> should()
      |> be_equal(409)
      |> or_fail_with("Expected A conflicting write returns HTTP 409")
    }),
  ])
}
