//// Contracts for services.

import dream_http_client/client.{get_host}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize_services}

pub fn tests() -> TestSuite {
  describe("services", [
    it("The configured client uses the designated example host", fn() {
      // Act
      let actual = get_host(initialize_services().forecasts)

      // Assert
      actual
      |> should()
      |> be_equal("forecasts.example.com")
      |> or_fail_with(
        "Expected The configured client uses the designated example host",
      )
    }),
  ])
}
