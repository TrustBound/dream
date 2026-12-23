//// Contracts for services.

import clock.{FixedClock, read_time}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/time/timestamp.{from_unix_seconds}
import services.{start_services, stop_services}
import services/rate_limiter_service.{default_config}

pub fn tests() -> TestSuite {
  describe("services", [
    it("The limiter uses the supplied clock", fn() {
      // Arrange
      let now = from_unix_seconds(1_700_000_000)
      let assert Ok(app) =
        start_services(
          "contract_limit_services",
          default_config(),
          FixedClock(now),
        )

      // Act
      let actual = {
        let time = read_time(app.clock)
        stop_services(app)
        time
      }

      // Assert
      actual
      |> should()
      |> be_equal(now)
      |> or_fail_with("Expected The limiter uses the supplied clock")
    }),
  ])
}
