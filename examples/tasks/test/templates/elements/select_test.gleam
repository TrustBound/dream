//// Rendering contracts for templates/elements/select.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/select.{render, render_tree}

const expected =
  "<label for=\"select-id\">\n  Email\n  <select id=\"select-id\" name=\"select-name\">\n    <span>Options html</span>\n  </select>\n</label>\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/select", [
    it("renders the select as text with its supplied values", fn() {
      // Act
      let html =
        render(
          select_id: "select-id",
          select_name: "select-name",
          label_text: "Email",
          options_html: "<span>Options html</span>",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/select")
    }),
    it("renders the select as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          select_id: "select-id",
          select_name: "select-name",
          label_text: "Email",
          options_html: "<span>Options html</span>",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/select")
    }),
  ])
}
