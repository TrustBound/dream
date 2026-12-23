//// Rendering contracts for templates/layouts/main_wrapper.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/layouts/main_wrapper.{render, render_tree}

const expected = "<main>\n  Main content\n</main>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/layouts/main_wrapper", [
    it("renders the main wrapper as text with its supplied values", fn() {
      // Act
      let html = render(main_content: "Main content")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/main_wrapper")
    }),
    it("renders the main wrapper as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(main_content: "Main content")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/main_wrapper")
    }),
  ])
}
