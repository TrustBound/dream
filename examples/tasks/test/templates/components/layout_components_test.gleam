//// Contracts for templates/components/layout_components.

import dream_test/matchers.{contain_string, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import templates/components/layout_components.{build_page}

pub fn tests() -> TestSuite {
  describe("templates/components/layout_components", [
    it("The page preserves supplied HTML", fn() {
      // Act
      let actual = build_page("Home", "<strong>Done</strong>")

      // Assert
      actual
      |> should()
      |> contain_string("<strong>Done</strong>")
      |> or_fail_with("Expected The page preserves supplied HTML")
    }),
  ])
}
