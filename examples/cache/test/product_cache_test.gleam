//// Contracts for product_cache.

import catalog.{Product}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/time/duration.{seconds}
import gleam/time/timestamp.{from_unix_seconds}
import product_cache.{Hit, find_product, new}

pub fn tests() -> TestSuite {
  describe("product_cache", [
    it("The second lookup hits the cache before expiration", fn() {
      // Arrange
      let product = Product("lamp", "Lamp", 499)
      let assert Ok(source) = catalog.new("contract_shop", 0, [product])
      let assert Ok(cache) = new("contract_cache", seconds(60))
      let now = from_unix_seconds(1_700_000_000)
      let assert Ok(_) = find_product(cache, source, "lamp", now)

      // Act
      let actual = find_product(cache, source, "lamp", now)

      // Assert
      actual
      |> should()
      |> be_equal(Ok(Hit(product)))
      |> or_fail_with(
        "Expected The second lookup hits the cache before expiration",
      )
    }),
  ])
}
