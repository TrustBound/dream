//// Contracts for operations/post_operations.

import dream_postgres/pool.{stop_pool}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import operations/post_operations.{find_posts}
import services.{initialize_services}

pub fn tests() -> TestSuite {
  describe("operations/post_operations", [
    it("A missing parent has no related rows", fn() {
      // Arrange
      let app_services = initialize_services()

      // Act
      let actual = {
        let outcome = find_posts(-1, app_services.database.connection)
        stop_pool(app_services.database.connection)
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
