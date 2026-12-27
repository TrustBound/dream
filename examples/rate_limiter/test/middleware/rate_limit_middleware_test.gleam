//// Contracts for middleware/rate_limit_middleware.

import clock.{FixedClock}
import contract_request.{make_request}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/http/response.{create_empty_response}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/time/timestamp.{from_unix_seconds}
import middleware/rate_limit_middleware.{apply_rate_limit_middleware}
import services.{start_services, stop_services}
import services/rate_limiter_service.{default_config}

pub fn tests() -> TestSuite {
  describe("middleware/rate_limit_middleware", [
    it("The first request passes through the limiter", fn() {
      // Arrange
      let now = from_unix_seconds(1_700_000_000)
      let assert Ok(app) =
        start_services(
          "contract_limit_middleware",
          default_config(),
          FixedClock(now),
        )
      let request = make_request(Get, "/")

      // Act
      let actual = {
        let code =
          apply_rate_limit_middleware(request, EmptyContext, app, fn(_, _, _) {
            create_empty_response(202)
          }).status
        stop_services(app)
        code
      }

      // Assert
      actual
      |> should()
      |> be_equal(202)
      |> or_fail_with("Expected The first request passes through the limiter")
    }),
  ])
}
