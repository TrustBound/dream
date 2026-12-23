//// Rendering contracts for templates/layouts/footer.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/layouts/footer.{render, render_tree}

const expected =
  "<footer>\n  <small>Built with Dream + HTMX + Pico CSS</small>\n</footer>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/layouts/footer", [
    it("renders the footer as text with its supplied values", fn() {
      // Act
      let html = render()

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/footer")
    }),
    it("renders the footer as a tree with its supplied values", fn() {
      // Act
      let html = render_tree() |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/footer")
    }),
  ])
}
