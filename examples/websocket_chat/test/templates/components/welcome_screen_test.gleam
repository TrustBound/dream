//// Rendering contracts for templates/components/welcome_screen.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/welcome_screen.{render, render_tree}

const expected =
  "<div id=\"welcomeScreen\" class=\"welcome-screen\">\n    <div>\n        <h1>💬 Dream WebSocket Chat</h1>\n        <p>Enter your name to join the chat</p>\n    </div>\n    <div class=\"welcome-form\">\n        Name input\n        Join button\n    </div>\n</div>\n\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/welcome_screen", [
    it("renders the welcome screen as text with its supplied values", fn() {
      // Act
      let html = render(name_input: "Name input", join_button: "Join button")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/welcome_screen")
    }),
    it("renders the welcome screen as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(name_input: "Name input", join_button: "Join button")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/welcome_screen")
    }),
  ])
}
