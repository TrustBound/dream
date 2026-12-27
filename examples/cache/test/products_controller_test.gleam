//// Contracts for products_controller.

import contract_request.{make_request}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import products_controller.{show}
import shop_setup.{start_shop, stop_shop}

pub fn tests() -> TestSuite {
  describe("products_controller", [
    it("A lookup requires the product identifier", fn() {
      // Arrange
      let assert Ok(app) = start_shop("contract_shop_controller")
      let request = make_request(Get, "/")

      // Act
      let actual = {
        let code = show(request, EmptyContext, app).status
        let assert Ok(Nil) = stop_shop(app)
        code
      }

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with("Expected A lookup requires the product identifier")
    }),
  ])
}
