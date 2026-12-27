//// Rendering contracts for templates/elements/input.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/input.{render, render_tree}

const expected =
  "<input type=\"text\" id=\"Id\" placeholder=\"Enter your name\" value=\"Value\" disabled />\n\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/input", [
    it("renders the input as text with its supplied values", fn() {
      // Act
      let html =
        render(
          id: "Id",
          placeholder: "Enter your name",
          value: "Value",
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
          id: "Id",
          placeholder: "Enter your name",
          value: "Value",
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
