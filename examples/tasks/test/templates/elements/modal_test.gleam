//// Rendering contracts for templates/elements/modal.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/modal.{render, render_tree}

const expected =
  "<dialog id=\"modal-id\">\n  <article>\n    <header>\n      <h2>Modal title</h2>\n    </header>\n    <section>\n      Modal content\n    </section>\n    <footer>\n      <button onclick=\"document.getElementById('modal-id').close()\">Close</button>\n    </footer>\n  </article>\n</dialog>\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/modal", [
    it("renders the modal as text with its supplied values", fn() {
      // Act
      let html =
        render(
          modal_id: "modal-id",
          modal_title: "Modal title",
          modal_content: "Modal content",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/modal")
    }),
    it("renders the modal as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          modal_id: "modal-id",
          modal_title: "Modal title",
          modal_content: "Modal content",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/modal")
    }),
  ])
}
