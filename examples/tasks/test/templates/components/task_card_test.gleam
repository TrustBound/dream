//// Rendering contracts for templates/components/task_card.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/task_card.{render, render_tree}

const expected =
  "<article id=\"task-task-id\" disabled onclick=\"closeAllEditorsBeforeEdit(event, this)\">\n  <span>Checkbox html</span>\n  <section>\n    <h3>Ship documentation</h3>\n    <footer>\n      Priority badge\n      <span>Due date html</span>\n      <span>Tags html</span>\n    </footer>\n  </section>\n  <aside>\n    Edit button\n    Delete button\n  </aside>\n</article>"

pub fn tests() -> TestSuite {
  describe("templates/components/task_card", [
    it("renders the task card as text with its supplied values", fn() {
      // Act
      let html =
        render(
          task_id: "task-id",
          attributes: "disabled",
          checkbox_html: "<span>Checkbox html</span>",
          title: "Ship documentation",
          priority_badge: "Priority badge",
          due_date_html: "<span>Due date html</span>",
          tags_html: "<span>Tags html</span>",
          edit_button: "Edit button",
          delete_button: "Delete button",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/task_card")
    }),
    it("renders the task card as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          task_id: "task-id",
          attributes: "disabled",
          checkbox_html: "<span>Checkbox html</span>",
          title: "Ship documentation",
          priority_badge: "Priority badge",
          due_date_html: "<span>Due date html</span>",
          tags_html: "<span>Tags html</span>",
          edit_button: "Edit button",
          delete_button: "Delete button",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/task_card")
    }),
  ])
}
