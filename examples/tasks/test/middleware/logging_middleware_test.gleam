//// Contracts for middleware/logging_middleware.

import config.{load}
import context.{new}
import contract_request.{make_request}
import dream/http/request.{Get}
import dream/http/response.{create_empty_response}
import dream_postgres/pool.{stop_pool}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import middleware/logging_middleware.{apply_logging_middleware}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("middleware/logging_middleware", [
    it("Logging preserves the status of the next handler", fn() {
      // Arrange
      let assert Ok(settings) = load()
      let app_services = initialize(settings)
      let request = make_request(Get, "/tasks")

      // Act
      let actual = {
        let outcome =
          apply_logging_middleware(request, new(), app_services, fn(_, _, _) {
            create_empty_response(204)
          }).status
        stop_pool(app_services.database)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_equal(204)
      |> or_fail_with(
        "Expected Logging preserves the status of the next handler",
      )
    }),
  ])
}
