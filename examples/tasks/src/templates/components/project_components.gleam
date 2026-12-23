//// Project composition - calls project templates

import gleam/int.{to_string}
import gleam/option.{None, Some}
import gleam/string.{join}
import templates/components/project_card
import templates/components/project_form
import templates/components/project_list
import templates/elements/button
import templates/elements/list_item
import templates/elements/paragraph
import types/project.{type Project}
import utilities/html_helpers.{create_htmx_attribute, join_attributes}

/// Render the project card for the task page.
///
/// ```gleam
/// import templates/components/project_components.{create_project_card}
///
/// pub fn render_example(project) {
///   create_project_card(project)
/// }
/// ```
pub fn create_project_card(project: Project) -> String {
  let project_id = to_string(project.id)
  let project_link = "/projects/" <> project_id

  let description_html = case project.description {
    Some(desc) -> paragraph.render(text_content: desc)
    None -> ""
  }

  let delete_btn_attrs =
    join_attributes([
      create_htmx_attribute("delete", "/projects/" <> project_id),
      create_htmx_attribute("target", "closest article"),
      create_htmx_attribute("swap", "outerHTML"),
      create_htmx_attribute("confirm", "Delete this project?"),
    ])

  let delete_btn =
    button.render(
      button_id: "delete-project-" <> project_id,
      button_type: "button",
      button_text: "Delete",
      attributes: delete_btn_attrs,
    )

  project_card.render(
    project_id: project_id,
    project_name: project.name,
    project_link: project_link,
    description_html: description_html,
    delete_button: delete_btn,
  )
}

/// Render the project list for the task page.
///
/// ```gleam
/// import templates/components/project_components.{create_project_list}
///
/// pub fn render_example(projects) {
///   create_project_list(projects)
/// }
/// ```
pub fn create_project_list(projects: List(Project)) -> String {
  let items =
    projects
    |> apply_to_list(fn(project) {
      let card = create_project_card(project)
      list_item.render(item_content: card)
    })
    |> join("\n")

  project_list.render(list_items: items)
}

/// Render the fields used to submit a new project.
///
/// ```gleam
/// import templates/components/project_components.{project_form_html}
///
/// pub fn render_example() {
///   project_form_html()
/// }
/// ```
pub fn project_form_html() -> String {
  let fields = ""
  // TODO: build fields using form_components
  project_form.render(form_fields: fields)
}

// Helper
fn apply_to_list(list: List(a), f: fn(a) -> b) -> List(b) {
  case list {
    [] -> []
    [head, ..tail] -> [f(head), ..apply_to_list(tail, f)]
  }
}
