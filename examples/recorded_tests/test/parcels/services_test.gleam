//// Contracts for parcels/services.

import dream_http_client/client.{get_host}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import parcels/services.{initialize_services}

pub fn tests() -> TestSuite {
  describe("parcels/services", [
    it("The carrier token is configured for the carrier host", fn() {
      // Arrange
      let assert Ok(app) = initialize_services()

      // Act
      let actual = get_host(app.carrier)

      // Assert
      actual
      |> should()
      |> be_equal("api.carrier.example")
      |> or_fail_with(
        "Expected The carrier token is configured for the carrier host",
      )
    }),
  ])
}
