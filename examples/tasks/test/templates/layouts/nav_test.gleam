//// Rendering contracts for templates/layouts/nav.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/layouts/nav.{render, render_tree}

const expected =
  "<nav>\n  <ul>\n    <li><strong>Task App</strong></li>\n  </ul>\n  <ul>\n    <li><a href=\"/\">Tasks</a></li>\n    <li><a href=\"/projects\">Projects</a></li>\n  </ul>\n</nav>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/layouts/nav", [
    it("renders the nav as text with its supplied values", fn() {
      // Act
      let html = render()

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/nav")
    }),
    it("renders the nav as a tree with its supplied values", fn() {
      // Act
      let html = render_tree() |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/nav")
    }),
  ])
}
