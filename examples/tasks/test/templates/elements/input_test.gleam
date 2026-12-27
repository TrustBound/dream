//// Rendering contracts for templates/elements/input.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/input.{render, render_tree}

const expected =
  "<label for=\"input-id\">\n  <span>Email</span>\n  <input \n    id=\"input-id\" \n    name=\"input-name\" \n    type=\"text\" \n    value=\"Input value\"\n    placeholder=\"Enter your name\"\n    disabled>\n</label>\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/input", [
    it("renders the input as text with its supplied values", fn() {
      // Act
      let html =
        render(
          input_id: "input-id",
          input_name: "input-name",
          input_type: "text",
          input_value: "Input value",
          label_text: "Email",
          placeholder: "Enter your name",
          attributes: "disabled",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/input")
    }),
    it("renders the input as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          input_id: "input-id",
          input_name: "input-name",
          input_type: "text",
          input_value: "Input value",
          label_text: "Email",
          placeholder: "Enter your name",
          attributes: "disabled",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/input")
    }),
  ])
}
