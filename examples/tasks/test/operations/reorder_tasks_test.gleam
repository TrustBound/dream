//// Contracts for operations/reorder_tasks.

import config.{load}
import dream_postgres/pool.{stop_pool}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import operations/reorder_tasks.{apply_order}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("operations/reorder_tasks", [
    it("An empty reorder returns no changed tasks", fn() {
      // Arrange
      let assert Ok(settings) = load()
      let app_services = initialize(settings)

      // Act
      let actual = {
        let outcome = apply_order([], app_services.database)
        stop_pool(app_services.database)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_equal(Ok([]))
      |> or_fail_with("Expected An empty reorder returns no changed tasks")
    }),
  ])
}
