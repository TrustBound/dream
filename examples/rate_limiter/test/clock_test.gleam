//// Contracts for clock.

import clock.{FixedClock, read_time}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/time/timestamp.{from_unix_seconds}

pub fn tests() -> TestSuite {
  describe("clock", [
    it("A fixed clock preserves the configured instant", fn() {
      // Arrange
      let now = from_unix_seconds(1_700_000_000)

      // Act
      let actual = read_time(FixedClock(now))

      // Assert
      actual
      |> should()
      |> be_equal(now)
      |> or_fail_with("Expected A fixed clock preserves the configured instant")
    }),
  ])
}
