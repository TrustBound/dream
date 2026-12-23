//// Contracts for services/rate_limiter_service.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/time/timestamp.{from_unix_seconds}
import services/rate_limiter_service.{
  Allowed, count_request, default_config, new,
}

pub fn tests() -> TestSuite {
  describe("services/rate_limiter_service", [
    it("The first request spends one unit of the ten request budget", fn() {
      // Arrange
      let assert Ok(limiter) = new("contract_budget", default_config())
      let now = from_unix_seconds(1_700_000_000)

      // Act
      let actual = count_request(limiter, "client", now)

      // Assert
      actual
      |> should()
      |> be_equal(Ok(Allowed(10, 9)))
      |> or_fail_with(
        "Expected The first request spends one unit of the ten request budget",
      )
    }),
  ])
}
