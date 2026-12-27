//// Rendering contracts for templates/pages/project.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/pages/project.{render, render_tree}

const expected =
  "<section>\n    <header>\n        <h1>Release</h1>\n        <button id=\"add-task-btn\" onclick=\"insertNewTask()\">+</button>\n        <p>Project description</p>\n    </header>\n    Task list\n    <footer>\n        <a href=\"/\">Back to All Todos</a>\n    </footer>\n</section>"

pub fn tests() -> TestSuite {
  describe("templates/pages/project", [
    it("renders the project as text with its supplied values", fn() {
      // Act
      let html =
        render(
          project_name: "Release",
          project_description: "Project description",
          task_list: "Task list",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/pages/project")
    }),
    it("renders the project as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          project_name: "Release",
          project_description: "Project description",
          task_list: "Task list",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/pages/project")
    }),
  ])
}
