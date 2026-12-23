//// Contracts for templates/components/task_components.

import dream_test/matchers.{contain_string, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import templates/components/task_components.{create_task_list}

pub fn tests() -> TestSuite {
  describe("templates/components/task_components", [
    it("The empty task collection retains its update target", fn() {
      // Act
      let actual = create_task_list([], [])

      // Assert
      actual
      |> should()
      |> contain_string("id=\"task-list\"")
      |> or_fail_with(
        "Expected The empty task collection retains its update target",
      )
    }),
  ])
}
