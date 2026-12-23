//// Contracts for templates/components/project_components.

import dream_test/matchers.{contain_string, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import templates/components/project_components.{create_project_list}

pub fn tests() -> TestSuite {
  describe("templates/components/project_components", [
    it("The empty project collection still renders a list", fn() {
      // Act
      let actual = create_project_list([])

      // Assert
      actual
      |> should()
      |> contain_string("<ul>")
      |> or_fail_with(
        "Expected The empty project collection still renders a list",
      )
    }),
  ])
}
