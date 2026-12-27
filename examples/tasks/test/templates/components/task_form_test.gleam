//// Rendering contracts for templates/components/task_form.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/task_form.{render, render_tree}

const expected =
  "<form hx-post=\"/tasks\" hx-target=\"#tasks\" hx-swap=\"innerHTML\" required>\n  Form fields\n  <button type=\"submit\">Save</button>\n</form>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/task_form", [
    it("renders the task form as text with its supplied values", fn() {
      // Act
      let html =
        render(
          form_action: "/tasks",
          form_method: "post",
          form_target: "#tasks",
          form_swap: "innerHTML",
          form_attrs: "required",
          form_fields: "Form fields",
          submit_text: "Save",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/task_form")
    }),
    it("renders the task form as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          form_action: "/tasks",
          form_method: "post",
          form_target: "#tasks",
          form_swap: "innerHTML",
          form_attrs: "required",
          form_fields: "Form fields",
          submit_text: "Save",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/task_form")
    }),
  ])
}
