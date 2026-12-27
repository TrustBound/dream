//// Rendering contracts for templates/components/messages_container.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/messages_container.{render, render_tree}

const expected = "<div class=\"messages\" id=\"messages\"></div>\n\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/messages_container", [
    it("renders the messages container as text with its supplied values", fn() {
      // Act
      let html = render()

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with(
        "Check the HTML of templates/components/messages_container",
      )
    }),
    it(
      "renders the messages container as a tree with its supplied values",
      fn() {
        // Act
        let html = render_tree() |> to_string

        // Assert
        html
        |> should()
        |> be_equal(expected)
        |> or_fail_with(
          "Check the HTML of templates/components/messages_container",
        )
      },
    ),
  ])
}
