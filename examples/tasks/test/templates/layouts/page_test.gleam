//// Rendering contracts for templates/layouts/page.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/layouts/page.{render, render_tree}

const expected =
  "<!DOCTYPE html>\n<html lang=\"en\">\n\n<head>\n    <meta charset=\"UTF-8\">\n    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n    <title>Team tasks</title>\n    <link rel=\"stylesheet\" href=\"/public/styles.css\">\n</head>\n\n<body>\n    Page content\n</body>\n\n</html>"

pub fn tests() -> TestSuite {
  describe("templates/layouts/page", [
    it("renders the page as text with its supplied values", fn() {
      // Act
      let html = render(page_title: "Team tasks", page_content: "Page content")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/page")
    }),
    it("renders the page as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(page_title: "Team tasks", page_content: "Page content")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/page")
    }),
  ])
}
