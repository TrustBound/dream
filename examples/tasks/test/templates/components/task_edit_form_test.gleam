//// Rendering contracts for templates/components/task_edit_form.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/task_edit_form.{render, render_tree}

const expected =
  "<article id=\"task-task-id\">\n  <form hx-put=\"/tasks\" hx-target=\"#task-task-id\" hx-swap=\"outerHTML\">\n    Form fields\n    <button type=\"submit\">Save</button>\n  </form>\n</article>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/task_edit_form", [
    it("renders the task edit form as text with its supplied values", fn() {
      // Act
      let html =
        render(
          task_id: "task-id",
          form_action: "/tasks",
          form_fields: "Form fields",
          submit_text: "Save",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/task_edit_form")
    }),
    it("renders the task edit form as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          task_id: "task-id",
          form_action: "/tasks",
          form_fields: "Form fields",
          submit_text: "Save",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/task_edit_form")
    }),
  ])
}
