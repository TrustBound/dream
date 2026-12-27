//// Rendering contracts for templates/elements/badge.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/badge.{render, render_tree}

const expected = "<mark>High</mark>\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/badge", [
    it("renders the badge as text with its supplied values", fn() {
      // Act
      let html = render(badge_text: "High")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/badge")
    }),
    it("renders the badge as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(badge_text: "High")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/badge")
    }),
  ])
}
