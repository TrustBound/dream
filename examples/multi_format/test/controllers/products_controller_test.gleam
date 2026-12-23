//// Contracts for controllers/products_controller.

import context.{AppContext}
import contract_request.{make_request}
import controllers/products_controller.{show}
import dream/http/request.{Get}
import dream_postgres/pool.{stop_pool}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize_services}

pub fn tests() -> TestSuite {
  describe("controllers/products_controller", [
    it("The controller rejects a missing route parameter", fn() {
      // Arrange
      let app_services = initialize_services()
      let request = make_request(Get, "/")

      // Act
      let actual = {
        let outcome =
          show(request, AppContext(request_id: "test"), app_services).status
        stop_pool(app_services.database.connection)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with(
        "Expected The controller rejects a missing route parameter",
      )
    }),
  ])
}
