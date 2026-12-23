//// Contracts for config.

import config.{load}
import dream_test/matchers.{be_true, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import envoy.{get}

pub fn tests() -> TestSuite {
  describe("config", [
    it("Configuration reads the database URL from the process", fn() {
      // Arrange
      let assert Ok(expected) = get("DATABASE_URL")

      // Act
      let actual = {
        let assert Ok(config) = load()
        config.database_url == expected
      }

      // Assert
      actual
      |> should()
      |> be_true()
      |> or_fail_with(
        "Expected Configuration reads the database URL from the process",
      )
    }),
  ])
}
