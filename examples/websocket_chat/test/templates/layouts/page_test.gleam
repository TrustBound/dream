//// Rendering contracts for templates/layouts/page.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/layouts/page.{render, render_tree}

const expected =
  "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n    <meta charset=\"UTF-8\">\n    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n    <title>Ship documentation</title>\n    <link rel=\"stylesheet\" href=\"/assets/styles/chat.css\">\n</head>\n<body>\n    Content\n    <script src=\"/assets/scripts/chat.js\"></script>\n</body>\n</html>\n"

pub fn tests() -> TestSuite {
  describe("templates/layouts/page", [
    it("renders the page as text with its supplied values", fn() {
      // Act
      let html = render(title: "Ship documentation", content: "Content")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/page")
    }),
    it("renders the page as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(title: "Ship documentation", content: "Content")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/layouts/page")
    }),
  ])
}
