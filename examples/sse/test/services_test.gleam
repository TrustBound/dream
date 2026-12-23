//// Contracts for services.

import dream/services/broadcaster.{count_subscribers}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("services", [
    it("No connections are subscribed at startup", fn() {
      // Arrange
      let app = initialize()

      // Act
      let actual = count_subscribers(app.ticker)

      // Assert
      actual
      |> should()
      |> be_equal(Ok(0))
      |> or_fail_with("Expected No connections are subscribed at startup")
    }),
  ])
}
