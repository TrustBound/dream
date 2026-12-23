//// Contracts for links/configuration.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import links/configuration.{load}

pub fn tests() -> TestSuite {
  describe("links/configuration", [
    it("The links server accepts the configured port", fn() {
      // Act
      let actual = {
        let assert Ok(configuration) = load()
        configuration.port
      }

      // Assert
      actual
      |> should()
      |> be_equal(3188)
      |> or_fail_with("Expected The links server accepts the configured port")
    }),
  ])
}
