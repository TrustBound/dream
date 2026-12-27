//// Contracts for views/api_view.

import dream_test/matchers.{contain_string, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import views/api_view.{format_status}

pub fn tests() -> TestSuite {
  describe("views/api_view", [
    it("The status page identifies the limit headers", fn() {
      // Act
      let actual = format_status()

      // Assert
      actual
      |> should()
      |> contain_string("X-RateLimit-")
      |> or_fail_with("Expected The status page identifies the limit headers")
    }),
  ])
}
