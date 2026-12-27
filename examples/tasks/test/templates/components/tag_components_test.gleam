//// Contracts for templates/components/tag_components.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import templates/components/tag_components.{create_tag_list}

pub fn tests() -> TestSuite {
  describe("templates/components/tag_components", [
    it("No tags produce no footer", fn() {
      // Act
      let actual = create_tag_list([])

      // Assert
      actual
      |> should()
      |> be_equal("")
      |> or_fail_with("Expected No tags produce no footer")
    }),
  ])
}
