//// Contracts for forecast_service.

import dream_http_client/client.{get_port}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import forecast_service.{base_request}
import gleam/http.{Http}
import gleam/option.{Some}

pub fn tests() -> TestSuite {
  describe("forecast_service", [
    it("The base request preserves a custom port", fn() {
      // Act
      let actual = get_port(base_request(Http, "localhost", 4581))

      // Assert
      actual
      |> should()
      |> be_equal(Some(4581))
      |> or_fail_with("Expected The base request preserves a custom port")
    }),
  ])
}
