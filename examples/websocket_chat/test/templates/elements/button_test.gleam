//// Rendering contracts for templates/elements/button.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/button.{render, render_tree}

const expected = "<button id=\"Id\" disabled>Text</button>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/button", [
    it("renders the button as text with its supplied values", fn() {
      // Act
      let html = render(id: "Id", text: "Text", attributes: "disabled")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/button")
    }),
    it("renders the button as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(id: "Id", text: "Text", attributes: "disabled")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/button")
    }),
  ])
}
