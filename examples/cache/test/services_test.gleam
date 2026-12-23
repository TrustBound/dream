//// Contracts for services.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import shop_setup.{start_shop, stop_shop}

pub fn tests() -> TestSuite {
  describe("services", [
    it("Stopping a shop releases its table names", fn() {
      // Arrange
      let assert Ok(first) = start_shop("contract_shop_restart")
      let assert Ok(Nil) = stop_shop(first)

      // Act
      let actual = {
        let assert Ok(reopened) = start_shop("contract_shop_restart")
        stop_shop(reopened)
      }

      // Assert
      actual
      |> should()
      |> be_equal(Ok(Nil))
      |> or_fail_with("Expected Stopping a shop releases its table names")
    }),
  ])
}
