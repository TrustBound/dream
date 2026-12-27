//// Contracts for utilities/response_helpers.

import dream/http/error.{BadRequest}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import utilities/response_helpers.{handle_error}

pub fn tests() -> TestSuite {
  describe("utilities/response_helpers", [
    it("A malformed request maps to HTTP 400", fn() {
      // Act
      let actual = handle_error(BadRequest("Missing name")).status

      // Assert
      actual
      |> should()
      |> be_equal(400)
      |> or_fail_with("Expected A malformed request maps to HTTP 400")
    }),
  ])
}
