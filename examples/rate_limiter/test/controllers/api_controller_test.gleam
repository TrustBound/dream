//// Contracts for controllers/api_controller.

import clock.{FixedClock}
import contract_request.{make_request}
import controllers/api_controller.{welcome}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/time/timestamp.{from_unix_seconds}
import services.{start_services, stop_services}
import services/rate_limiter_service.{default_config}

pub fn tests() -> TestSuite {
  describe("controllers/api_controller", [
    it("The welcome route is available without a token", fn() {
      // Arrange
      let now = from_unix_seconds(1_700_000_000)
      let assert Ok(app) =
        start_services("contract_limit_api", default_config(), FixedClock(now))
      let request = make_request(Get, "/")

      // Act
      let actual = {
        let code = welcome(request, EmptyContext, app).status
        stop_services(app)
        code
      }

      // Assert
      actual
      |> should()
      |> be_equal(200)
      |> or_fail_with("Expected The welcome route is available without a token")
    }),
  ])
}
