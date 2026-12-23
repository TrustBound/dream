//// Rendering contracts for templates/pages/chat.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/pages/chat.{render, render_tree}

const expected =
  "Welcome screen\n<div id=\"chatScreen\" class=\"container\">\n    Header\n    Messages\n    Input area\n</div>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/pages/chat", [
    it("renders the chat as text with its supplied values", fn() {
      // Act
      let html =
        render(
          welcome_screen: "Welcome screen",
          header: "Header",
          messages: "Messages",
          input_area: "Input area",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/pages/chat")
    }),
    it("renders the chat as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          welcome_screen: "Welcome screen",
          header: "Header",
          messages: "Messages",
          input_area: "Input area",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/pages/chat")
    }),
  ])
}
