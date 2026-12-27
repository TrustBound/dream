//// Rendering contracts for templates/pages/error.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/pages/error.{render, render_tree}

const expected =
  "<section>\n    <header>\n        <h1>Project missing</h1>\n    </header>\n    <p>The project was deleted.</p>\n    <footer>\n        <a href=\"/\">Back to Tasks</a>\n    </footer>\n</section>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/pages/error", [
    it("renders the error as text with its supplied values", fn() {
      // Act
      let html =
        render(
          error_title: "Project missing",
          error_message: "The project was deleted.",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/pages/error")
    }),
    it("renders the error as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          error_title: "Project missing",
          error_message: "The project was deleted.",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/pages/error")
    }),
  ])
}
