//// Contracts for services/database.

import dream_postgres/pool.{stop_pool}
import dream_postgres/query.{affected, query}
import dream_test/matchers.{be_ok, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services/database.{initialize}

pub fn tests() -> TestSuite {
  describe("services/database", [
    it("The configured pool answers a PostgreSQL query", fn() {
      // Arrange
      let pool = initialize()

      // Act
      let actual = {
        let outcome = query("SELECT 1") |> affected(pool)
        stop_pool(pool)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_ok()
      |> or_fail_with("Expected The configured pool answers a PostgreSQL query")
    }),
  ])
}
