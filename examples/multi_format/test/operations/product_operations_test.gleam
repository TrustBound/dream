//// Contracts for operations/product_operations.

import dream/http/error.{NotFound}
import dream_postgres/pool.{stop_pool}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import operations/product_operations.{get_product}
import services.{initialize_services}

pub fn tests() -> TestSuite {
  describe("operations/product_operations", [
    it("An absent product maps to a not found error", fn() {
      // Arrange
      let app_services = initialize_services()

      // Act
      let actual = {
        let outcome = get_product(-1, app_services.database.connection)
        stop_pool(app_services.database.connection)
        outcome
      }

      // Assert
      actual
      |> should()
      |> be_equal(Error(NotFound("Product not found")))
      |> or_fail_with("Expected An absent product maps to a not found error")
    }),
  ])
}
