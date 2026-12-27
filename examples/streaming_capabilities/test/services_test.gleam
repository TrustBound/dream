//// Contracts for services.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{Services, new}

pub fn tests() -> TestSuite {
  describe("services", [
    it("The stream transforms require no external client", fn() {
      // Act
      let actual = new()

      // Assert
      actual
      |> should()
      |> be_equal(Services)
      |> or_fail_with(
        "Expected The stream transforms require no external client",
      )
    }),
  ])
}
