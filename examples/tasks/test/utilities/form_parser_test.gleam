//// Contracts for utilities/form_parser.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import utilities/form_parser.{parse_form_body}

pub fn tests() -> TestSuite {
  describe("utilities/form_parser", [
    it("Form values decode plus and percent escapes independently", fn() {
      // Act
      let actual = parse_form_body("name=Red+%26+Blue")

      // Assert
      actual
      |> should()
      |> be_equal([#("name", "Red & Blue")])
      |> or_fail_with(
        "Expected Form values decode plus and percent escapes independently",
      )
    }),
  ])
}
