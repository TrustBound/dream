//// Rendering contracts for templates/components/input_area.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/input_area.{render, render_tree}

const expected =
  "<div class=\"input-area\">\n    <div class=\"input-group\">\n        Message input\n        Send button\n    </div>\n</div>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/input_area", [
    it("renders the input area as text with its supplied values", fn() {
      // Act
      let html =
        render(message_input: "Message input", send_button: "Send button")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/input_area")
    }),
    it("renders the input area as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(message_input: "Message input", send_button: "Send button")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/input_area")
    }),
  ])
}
