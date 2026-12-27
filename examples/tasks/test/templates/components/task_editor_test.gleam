//// Rendering contracts for templates/components/task_editor.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/task_editor.{render, render_tree}

const expected =
  "<article id=\"task-task-id\" disabled>\n    <span>Checkbox html</span>\n    <section>\n        <span>Title input html</span>\n        <span>Description textarea html</span>\n    </section>\n    <footer>\n        <span>Due date input html</span>\n        <span>Tag button html</span>\n        <aside id=\"tag-selector-task-id\"><span>Tag selector html</span></aside>\n    </footer>\n</article>"

pub fn tests() -> TestSuite {
  describe("templates/components/task_editor", [
    it("renders the task editor as text with its supplied values", fn() {
      // Act
      let html =
        render(
          task_id: "task-id",
          attributes: "disabled",
          checkbox_html: "<span>Checkbox html</span>",
          title_input_html: "<span>Title input html</span>",
          description_textarea_html: "<span>Description textarea html</span>",
          due_date_input_html: "<span>Due date input html</span>",
          tag_button_html: "<span>Tag button html</span>",
          tag_selector_html: "<span>Tag selector html</span>",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/task_editor")
    }),
    it("renders the task editor as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          task_id: "task-id",
          attributes: "disabled",
          checkbox_html: "<span>Checkbox html</span>",
          title_input_html: "<span>Title input html</span>",
          description_textarea_html: "<span>Description textarea html</span>",
          due_date_input_html: "<span>Due date input html</span>",
          tag_button_html: "<span>Tag button html</span>",
          tag_selector_html: "<span>Tag selector html</span>",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/task_editor")
    }),
  ])
}
