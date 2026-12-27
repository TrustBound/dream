//// Rendering contracts for templates/elements/paragraph.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/paragraph.{render, render_tree}

const expected = "<p>Text content</p>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/paragraph", [
    it("renders the paragraph as text with its supplied values", fn() {
      // Act
      let html = render(text_content: "Text content")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/paragraph")
    }),
    it("renders the paragraph as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(text_content: "Text content")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/paragraph")
    }),
  ])
}
