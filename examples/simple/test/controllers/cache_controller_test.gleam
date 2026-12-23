//// Contracts for controllers/cache_controller.

import contract_request.{make_request}
import controllers/cache_controller.{purge}
import dream/context.{EmptyContext}
import dream/http/request.{Get}
import dream/http/response.{Text}
import dream/router.{EmptyServices}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}

pub fn tests() -> TestSuite {
  describe("controllers/cache_controller", [
    it("Purging acknowledges the cache reset", fn() {
      // Arrange
      let request = make_request(Get, "/")

      // Act
      let actual = purge(request, EmptyContext, EmptyServices).body

      // Assert
      actual
      |> should()
      |> be_equal(Text("Cache purged"))
      |> or_fail_with("Expected Purging acknowledges the cache reset")
    }),
  ])
}
