//// Contracts for views/task_view.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import views/task_view.{list_to_json}

pub fn tests() -> TestSuite {
  describe("views/task_view", [
    it("An empty collection is a JSON array", fn() {
      // Act
      let actual = list_to_json([])

      // Assert
      actual
      |> should()
      |> be_equal("[]")
      |> or_fail_with("Expected An empty collection is a JSON array")
    }),
  ])
}
