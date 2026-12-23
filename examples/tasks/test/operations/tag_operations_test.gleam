//// Contracts for operations/tag_operations.

import config.{load}
import dream_postgres/pool.{stop_pool}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import operations/tag_operations.{get_tags_for_task}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("operations/tag_operations", [
    it("A missing parent has no related rows", fn() {
      // Arrange
      let assert Ok(settings) = load()
      let app_services = initialize(settings)

      // Act
      let actual = {
        let outcome = get_tags_for_task(-1, app_services.database)
        stop_pool(app_services.database)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_equal(Ok([]))
      |> or_fail_with("Expected A missing parent has no related rows")
    }),
  ])
}
