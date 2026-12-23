//// Rendering contracts for templates/elements/checkbox.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/checkbox.{render, render_tree}

const expected =
  "<label for=\"checkbox-id\">\n  <input \n    id=\"checkbox-id\" \n    name=\"checkbox-name\" \n    type=\"checkbox\" \n    checked\n    disabled>\n  <span>Email</span>\n</label>\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/checkbox", [
    it("renders the checkbox as text with its supplied values", fn() {
      // Act
      let html =
        render(
          checkbox_id: "checkbox-id",
          checkbox_name: "checkbox-name",
          label_text: "Email",
          checked_attr: "checked",
          attributes: "disabled",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/checkbox")
    }),
    it("renders the checkbox as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          checkbox_id: "checkbox-id",
          checkbox_name: "checkbox-name",
          label_text: "Email",
          checked_attr: "checked",
          attributes: "disabled",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/checkbox")
    }),
  ])
}
