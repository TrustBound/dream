//// Rendering contracts for templates/components/task_list.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/task_list.{render, render_tree}

const expected = "<ul id=\"task-list\">\n  List items\n</ul>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/task_list", [
    it("renders the task list as text with its supplied values", fn() {
      // Act
      let html = render(list_items: "List items")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/task_list")
    }),
    it("renders the task list as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(list_items: "List items")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/task_list")
    }),
  ])
}
