//// Rendering contracts for templates/components/tag_list.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/tag_list.{render, render_tree}

const expected = "<footer>\n  <span>Badges html</span>\n</footer>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/tag_list", [
    it("renders the tag list as text with its supplied values", fn() {
      // Act
      let html = render(badges_html: "<span>Badges html</span>")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/tag_list")
    }),
    it("renders the tag list as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(badges_html: "<span>Badges html</span>")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/tag_list")
    }),
  ])
}
