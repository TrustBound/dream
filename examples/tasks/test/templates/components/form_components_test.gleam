//// Contracts for templates/components/form_components.

import dream_test/matchers.{contain_string, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import templates/components/form_components.{create_submit_button}

pub fn tests() -> TestSuite {
  describe("templates/components/form_components", [
    it("The save action submits the form", fn() {
      // Act
      let actual = create_submit_button("save", "Save")

      // Assert
      actual
      |> should()
      |> contain_string("type=\"submit\"")
      |> or_fail_with("Expected The save action submits the form")
    }),
  ])
}
