//// Contracts for services.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{Services, initialize_services}

pub fn tests() -> TestSuite {
  describe("services", [
    it("Startup constructs the controller dependencies", fn() {
      // Act
      let actual = initialize_services()

      // Assert
      actual
      |> should()
      |> be_equal(Services)
      |> or_fail_with("Expected Startup constructs the controller dependencies")
    }),
  ])
}
