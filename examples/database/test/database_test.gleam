//// Contracts for database.

import database.{init_database}
import dream_postgres/pool.{stop_pool}
import dream_postgres/query.{affected, query}
import dream_test/matchers.{be_ok, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("database", [
    it("The configured pool answers a PostgreSQL query", fn() {
      // Arrange
      let assert Ok(pool) = init_database()

      // Act
      let actual = {
        let outcome = query("SELECT 1") |> affected(pool.connection)
        stop_pool(pool.connection)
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
