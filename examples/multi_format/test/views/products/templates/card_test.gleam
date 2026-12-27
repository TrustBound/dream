//// Rendering contracts for views/products/templates/card.

import dream_test/matchers.{contain_string, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/option.{None}
import gleam/string_tree.{to_string}
import sql.{GetProductRow}
import views/products/templates/card.{render, render_tree}

const expected = "<h3>Mug</h3>"

pub fn tests() -> TestSuite {
  describe("views/products/templates/card", [
    it("renders the card as text with its supplied values", fn() {
      // Act
      let html = render(product: GetProductRow(7, "Mug", 9.5, 12, None))

      // Assert
      html
      |> should()
      |> contain_string(expected)
      |> or_fail_with("Check the HTML of views/products/templates/card")
    }),
    it("renders the card as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(product: GetProductRow(7, "Mug", 9.5, 12, None))
        |> to_string

      // Assert
      html
      |> should()
      |> contain_string(expected)
      |> or_fail_with("Check the HTML of views/products/templates/card")
    }),
  ])
}
