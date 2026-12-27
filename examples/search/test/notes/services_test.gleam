//// Contracts for notes/services.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import notes/services.{opensearch_client, start_services, stop_services}

pub fn tests() -> TestSuite {
  describe("notes/services", [
    it("The index name stays with its service instance", fn() {
      // Arrange
      let assert Ok(app) =
        start_services("contract_services", opensearch_client())

      // Act
      let actual = {
        let index = app.index
        stop_services(app)
        index
      }

      // Assert
      actual
      |> should()
      |> be_equal("contract_services")
      |> or_fail_with("Expected The index name stays with its service instance")
    }),
  ])
}
