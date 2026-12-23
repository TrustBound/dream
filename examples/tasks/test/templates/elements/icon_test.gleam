//// Rendering contracts for templates/elements/icon.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/icon.{render, render_tree}

const expected = "<i data-lucide=\"pencil\"></i>\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/icon", [
    it("renders the icon as text with its supplied values", fn() {
      // Act
      let html = render(icon_name: "pencil")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/icon")
    }),
    it("renders the icon as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(icon_name: "pencil")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/icon")
    }),
  ])
}
