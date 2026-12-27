//// Contracts for lists/services.

import dream_postgres/pool.{stop_pool}
import dream_postgres/query.{affected, query}
import dream_test/matchers.{be_ok, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import lists/services.{initialize_services}

pub fn tests() -> TestSuite {
  describe("lists/services", [
    it("A configured database accepts a query", fn() {
      // Arrange
      let assert Ok(app) = initialize_services()

      // Act
      let actual = {
        let outcome = query("SELECT 1") |> affected(app.database)
        stop_pool(app.database)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_ok()
      |> or_fail_with("Expected A configured database accepts a query")
    }),
  ])
}
