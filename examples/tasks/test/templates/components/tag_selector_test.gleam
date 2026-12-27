//// Rendering contracts for templates/components/tag_selector.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/tag_selector.{render, render_tree}

const expected =
  "<details>\n  <summary>Add Tag</summary>\n  Create tag form\n  Tag buttons\n</details>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/tag_selector", [
    it("renders the tag selector as text with its supplied values", fn() {
      // Act
      let html =
        render(tag_buttons: "Tag buttons", create_tag_form: "Create tag form")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/tag_selector")
    }),
    it("renders the tag selector as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          tag_buttons: "Tag buttons",
          create_tag_form: "Create tag form",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/tag_selector")
    }),
  ])
}
