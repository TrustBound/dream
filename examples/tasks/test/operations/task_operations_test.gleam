//// Contracts for operations/task_operations.

import config.{load}
import dream/http/error.{NotFound}
import dream_postgres/pool.{stop_pool}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import operations/task_operations.{get_task}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("operations/task_operations", [
    it("An absent task maps to a not found error", fn() {
      // Arrange
      let assert Ok(settings) = load()
      let app_services = initialize(settings)

      // Act
      let actual = {
        let outcome = get_task(-1, app_services.database)
        stop_pool(app_services.database)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_equal(Error(NotFound("Task not found")))
      |> or_fail_with("Expected An absent task maps to a not found error")
    }),
  ])
}
