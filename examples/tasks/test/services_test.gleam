//// Contracts for services.

import config.{load}
import dream_postgres/pool.{stop_pool}
import dream_postgres/query.{affected, query}
import dream_test/matchers.{be_ok, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import services.{initialize}

pub fn tests() -> TestSuite {
  describe("services", [
    it("The configured pool answers a PostgreSQL query", fn() {
      // Arrange
      let assert Ok(settings) = load()
      let app_services = initialize(settings)

      // Act
      let actual = {
        let outcome = query("SELECT 1") |> affected(app_services.database)
        stop_pool(app_services.database)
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
