//// Contracts for controllers/posts_controller.

import context.{context}
import contract_request.{make_request}
import controllers/posts_controller.{index}
import dream/http/request.{Get}
import dream_postgres/pool.{stop_pool}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize_services}

pub fn tests() -> TestSuite {
  describe("controllers/posts_controller", [
    it("The controller rejects a missing route parameter", fn() {
      // Arrange
      let app_services = initialize_services()
      let request = make_request(Get, "/")

      // Act
      let actual = {
        let outcome = index(request, context, app_services).status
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
