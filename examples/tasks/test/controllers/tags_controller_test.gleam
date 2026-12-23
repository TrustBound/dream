//// Contracts for controllers/tags_controller.

import config.{load}
import context.{new}
import contract_request.{make_request}
import controllers/tags_controller.{get_task_tags}
import dream/http/request.{Get}
import dream_postgres/pool.{stop_pool}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("controllers/tags_controller", [
    it("The controller rejects a missing route parameter", fn() {
      // Arrange
      let assert Ok(settings) = load()
      let app_services = initialize(settings)
      let request = make_request(Get, "/")

      // Act
      let actual = {
        let outcome = get_task_tags(request, new(), app_services).status
        stop_pool(app_services.database)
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
