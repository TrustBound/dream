//// Rendering contracts for templates/elements/tag_button.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/elements/tag_button.{render, render_tree}

const expected =
  "<button hx-post=\"/tasks/task-id/tags?tag_id=tag-id\" hx-target=\"closest article\" hx-swap=\"outerHTML\">\n  Urgent\n</button>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/elements/tag_button", [
    it("renders the tag button as text with its supplied values", fn() {
      // Act
      let html =
        render(task_id: "task-id", tag_id: "tag-id", tag_name: "Urgent")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/tag_button")
    }),
    it("renders the tag button as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(task_id: "task-id", tag_id: "tag-id", tag_name: "Urgent")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/elements/tag_button")
    }),
  ])
}
