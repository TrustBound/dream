//// Rendering contracts for templates/elements/card.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/card.{render, render_tree}

const expected = "<article id=\"card-id\">\n  Card content\n</article>\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/card", [
    it("renders the card as text with its supplied values", fn() {
      // Act
      let html = render(card_id: "card-id", card_content: "Card content")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/card")
    }),
    it("renders the card as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(card_id: "card-id", card_content: "Card content")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/card")
    }),
  ])
}
