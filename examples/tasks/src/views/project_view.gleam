//// Project view - presentation layer

import gleam/json.{type Json, array, int, null, object, string, to_string}
import gleam/option.{type Option, None, Some, unwrap}
import templates/components/layout_components.{build_page}
import templates/components/project_components.{
  create_project_card, create_project_list, project_form_html,
}
import templates/components/task_components.{create_task_list}
import templates/pages/project.{render} as _
import types/project.{type Project}
import types/tag.{type Tag}
import types/task.{type Task}

/// Render project card for HTMX swap
///
/// ```gleam
/// import views/project_view.{card}
///
/// pub fn render_example(project) {
///   card(project)
/// }
/// ```
pub fn card(project: Project) -> String {
  create_project_card(project)
}

/// Render project detail page
///
/// ```gleam
/// import views/project_view.{create_show_page}
///
/// pub fn render_example(project, tasks, tags_by_task) {
///   create_show_page(project, tasks, tags_by_task)
/// }
/// ```
pub fn create_show_page(
  project: Project,
  tasks: List(Task),
  tags_by_task: List(#(Int, List(Tag))),
) -> String {
  let description = unwrap(project.description, "")
  let task_list = create_task_list(tasks, tags_by_task)

  let content =
    render(
      project_name: project.name,
      project_description: description,
      task_list: task_list,
    )

  build_page(project.name, content)
}

/// Render list of projects
///
/// ```gleam
/// import views/project_view.{find_page}
///
/// pub fn render_example(projects) {
///   find_page(projects)
/// }
/// ```
pub fn find_page(projects: List(Project)) -> String {
  let form = project_form_html()
  let list = create_project_list(projects)
  let content =
    "<section>"
    <> "<header><h1>Projects</h1></header>"
    <> form
    <> list
    <> "</section>"

  build_page("Projects", content)
}

/// Convert project to JSON
///
/// ```gleam
/// import views/project_view.{record_to_json}
///
/// pub fn render_example(project) {
///   record_to_json(project)
/// }
/// ```
pub fn record_to_json(project: Project) -> String {
  object([
    #("id", int(project.id)),
    #("name", string(project.name)),
    #("description", json_option_string(project.description)),
    #("color", json_option_string(project.color)),
    #("created_at", string(project.created_at)),
  ])
  |> to_string
}

/// Convert list of projects to JSON
///
/// ```gleam
/// import views/project_view.{list_to_json}
///
/// pub fn render_example(projects) {
///   list_to_json(projects)
/// }
/// ```
pub fn list_to_json(projects: List(Project)) -> String {
  array(projects, project_to_json_object)
  |> to_string
}

fn project_to_json_object(project: Project) -> Json {
  object([
    #("id", int(project.id)),
    #("name", string(project.name)),
    #("description", json_option_string(project.description)),
    #("color", json_option_string(project.color)),
    #("created_at", string(project.created_at)),
  ])
}

fn json_option_string(opt: Option(String)) -> Json {
  case opt {
    Some(value) -> string(value)
    None -> null()
  }
}
