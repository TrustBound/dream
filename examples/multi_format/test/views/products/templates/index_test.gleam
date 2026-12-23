//// Rendering contracts for views/products/templates/index.

import dream_test/matchers.{contain_string, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/option.{None}
import gleam/string_tree.{to_string}
import sql.{ListProductsRow}
import views/products/templates/index.{render, render_tree}

const expected = "<td>Mug</td>"

pub fn tests() -> TestSuite {
  describe("views/products/templates/index", [
    it("renders the index as text with its supplied values", fn() {
      // Act
      let html = render(products: [ListProductsRow(7, "Mug", 9.5, 12, None)])

      // Assert
      html
      |> should()
      |> contain_string(expected)
      |> or_fail_with("Check the HTML of views/products/templates/index")
    }),
    it("renders the index as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(products: [ListProductsRow(7, "Mug", 9.5, 12, None)])
        |> to_string

      // Assert
      html
      |> should()
      |> contain_string(expected)
      |> or_fail_with("Check the HTML of views/products/templates/index")
    }),
  ])
}
