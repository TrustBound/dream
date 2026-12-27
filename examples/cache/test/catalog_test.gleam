//// Contracts for catalog.

import catalog.{UnknownProduct, find_product, new}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("catalog", [
    it("The missing product error identifies the requested product", fn() {
      // Arrange
      let assert Ok(catalog) = new("contract_catalog", 0, [])

      // Act
      let actual = find_product(catalog, "missing")

      // Assert
      actual
      |> should()
      |> be_equal(Error(UnknownProduct("missing")))
      |> or_fail_with(
        "Expected The missing product error identifies the requested product",
      )
    }),
  ])
}
