//// Rendering contracts for templates/components/project_form.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import gleam/string_tree.{to_string}
import templates/components/project_form.{render, render_tree}

const expected =
  "<form hx-post=\"/projects\" hx-swap=\"beforebegin\">\n  Form fields\n  <button type=\"submit\">Create Project</button>\n</form>\n\n"

pub fn tests() -> TestSuite {
  describe("templates/components/project_form", [
    it("renders the project form as text with its supplied values", fn() {
      // Act
      let html = render(form_fields: "Form fields")

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/project_form")
    }),
    it("renders the project form as a tree with its supplied values", fn() {
      // Act
      let html =
        render_tree(form_fields: "Form fields")
        |> to_string

      // Assert
      html
      |> should()
      |> be_equal(expected)
      |> or_fail_with("Check the HTML of templates/components/project_form")
    }),
  ])
}
