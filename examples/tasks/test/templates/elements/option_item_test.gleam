//// Rendering contracts for templates/elements/option_item.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/option_item.{render, render_tree}

const expected = "<option value=\"high\" selected>High</option>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/option_item", [
    it("renders the option item as text with its supplied values", fn() {
      // Act
      let html =
        render(
          option_value: "high",
          option_label: "High",
          selected_attr: "selected",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/option_item")
    }),
    it("renders the option item as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          option_value: "high",
          option_label: "High",
          selected_attr: "selected",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/option_item")
    }),
  ])
}
