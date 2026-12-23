//// Rendering contracts for templates/components/chat_header.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/chat_header.{render, render_tree}

const expected =
  "<div class=\"header\">\n    <div class=\"header-content\">\n        <h1>💬 Dream WebSocket Chat</h1>\n        <div class=\"status\" id=\"status\">404</div>\n    </div>\n    Leave button\n</div>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/chat_header", [
    it("renders the chat header as text with its supplied values", fn() {
      // Act
      let html = render(status: "404", leave_button: "Leave button")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/chat_header")
    }),
    it("renders the chat header as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(status: "404", leave_button: "Leave button")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/chat_header")
    }),
  ])
}
