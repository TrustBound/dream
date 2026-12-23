//// Rendering contracts for templates/elements/list_item.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/list_item.{render, render_tree}

const expected = "<li>\n  Item content\n</li>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/list_item", [
    it("renders the list item as text with its supplied values", fn() {
      // Act
      let html = render(item_content: "Item content")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/list_item")
    }),
    it("renders the list item as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(item_content: "Item content")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/list_item")
    }),
  ])
}
