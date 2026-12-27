//// Contracts for services.

import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize_services}

pub fn tests() -> TestSuite {
  describe("services", [
    it("Startup needs no application services", fn() {
      // Act
      let actual = initialize_services()

      // Assert
      actual
      |> should()
      |> be_equal(EmptyServices)
      |> or_fail_with("Expected Startup needs no application services")
    }),
  ])
}
