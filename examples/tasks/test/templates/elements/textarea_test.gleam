//// Rendering contracts for templates/elements/textarea.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/textarea.{render, render_tree}

const expected =
  "<label for=\"textarea-id\">\n  <span>Email</span>\n  <textarea \n    id=\"textarea-id\" \n    name=\"textarea-name\"\n    placeholder=\"Enter your name\"\n    disabled>Textarea value</textarea>\n</label>\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/textarea", [
    it("renders the textarea as text with its supplied values", fn() {
      // Act
      let html =
        render(
          textarea_id: "textarea-id",
          textarea_name: "textarea-name",
          textarea_value: "Textarea value",
          label_text: "Email",
          placeholder: "Enter your name",
          attributes: "disabled",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/textarea")
    }),
    it("renders the textarea as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          textarea_id: "textarea-id",
          textarea_name: "textarea-name",
          textarea_value: "Textarea value",
          label_text: "Email",
          placeholder: "Enter your name",
          attributes: "disabled",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/textarea")
    }),
  ])
}
