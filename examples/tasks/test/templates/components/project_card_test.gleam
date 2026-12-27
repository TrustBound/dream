//// Rendering contracts for templates/components/project_card.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/project_card.{render, render_tree}

const expected =
  "<article id=\"project-project-id\">\n  <h3><a href=\"/projects/3\">Release</a></h3>\n  <span>Description html</span>\n  Delete button\n</article>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/project_card", [
    it("renders the project card as text with its supplied values", fn() {
      // Act
      let html =
        render(
          project_id: "project-id",
          project_name: "Release",
          project_link: "/projects/3",
          description_html: "<span>Description html</span>",
          delete_button: "Delete button",
        )

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/project_card")
    }),
    it("renders the project card as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(
          project_id: "project-id",
          project_name: "Release",
          project_link: "/projects/3",
          description_html: "<span>Description html</span>",
          delete_button: "Delete button",
        )
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/project_card")
    }),
  ])
}
