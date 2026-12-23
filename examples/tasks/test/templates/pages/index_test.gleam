//// Rendering contracts for templates/pages/index.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/pages/index.{render, render_tree}

const expected =
  "<section>\n    <header>\n        <h1>My Tasks</h1>\n        <button id=\"add-task-btn\" onclick=\"insertNewTask()\">+</button>\n    </header>\n    Task list\n</section>"

pub fn tests() -> TestSuite {
  describe("templates/pages/index", [
    it("renders the index as text with its supplied values", fn() {
      // Act
      let html = render(task_list: "Task list")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/pages/index")
    }),
    it("renders the index as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(task_list: "Task list")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/pages/index")
    }),
  ])
}
