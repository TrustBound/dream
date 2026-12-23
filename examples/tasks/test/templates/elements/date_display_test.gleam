//// Rendering contracts for templates/elements/date_display.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/date_display.{render, render_tree}

const expected = "<small>\n  <span>Icon html</span> 2026-01-20\n</small>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/date_display", [
    it("renders the date display as text with its supplied values", fn() {
      // Act
      let html =
        render(icon_html: "<span>Icon html</span>", date_text: "2026-01-20")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/date_display")
    }),
    it("renders the date display as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          icon_html: "<span>Icon html</span>",
          date_text: "2026-01-20",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/date_display")
    }),
  ])
}
