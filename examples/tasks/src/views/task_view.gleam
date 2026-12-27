//// Task view - presentation layer

import gleam/json.{type Json, array, bool, int, null, object, string, to_string}
import gleam/option.{type Option, None, Some}
import templates/components/layout_components.{build_page}
import templates/components/task_components.{
  create_task_card, create_task_editor, create_task_form, create_task_list,
}
import templates/pages/index.{render}
import types/tag.{type Tag}
import types/task.{type Task}

/// Render task card for HTMX swap
///
/// ```gleam
/// import views/task_view.{card}
///
/// pub fn render_example(task, tags) {
///   card(task, tags)
/// }
/// ```
pub fn card(task: Task, tags: List(Tag)) -> String {
  create_task_card(task, tags)
}

/// Render task edit form
///
/// ```gleam
/// import views/task_view.{create_edit_form}
///
/// pub fn render_example(task) {
///   create_edit_form(task)
/// }
/// ```
pub fn create_edit_form(task: Task) -> String {
  create_task_form(Some(task))
}

/// Render task editor (inline editing)
///
/// ```gleam
/// import views/task_view.{editor}
///
/// pub fn render_example(task, tags) {
///   editor(task, tags)
/// }
/// ```
pub fn editor(task: Task, tags: List(Tag)) -> String {
  create_task_editor(task, tags)
}

/// Render full index page with tasks
///
/// ```gleam
/// import views/task_view.{create_index_page}
///
/// pub fn render_example(tasks, tags_by_task) {
///   create_index_page(tasks, tags_by_task)
/// }
/// ```
pub fn create_index_page(
  tasks: List(Task),
  tags_by_task: List(#(Int, List(Tag))),
) -> String {
  let list = create_task_list(tasks, tags_by_task)
  let content = render(task_list: list)

  build_page("Tasks", content)
}

/// Convert task to JSON
///
/// ```gleam
/// import views/task_view.{record_to_json}
///
/// pub fn render_example(task) {
///   record_to_json(task)
/// }
/// ```
pub fn record_to_json(task: Task) -> String {
  object([
    #("id", int(task.id)),
    #("title", string(task.title)),
    #("description", json_option_string(task.description)),
    #("completed", bool(task.completed)),
    #("priority", int(task.priority)),
    #("due_date", json_option_string(task.due_date)),
    #("position", int(task.position)),
    #("project_id", json_option_int(task.project_id)),
    #("created_at", string(task.created_at)),
    #("updated_at", string(task.updated_at)),
  ])
  |> to_string
}

/// Convert list of tasks to JSON
///
/// ```gleam
/// import views/task_view.{list_to_json}
///
/// pub fn render_example(tasks) {
///   list_to_json(tasks)
/// }
/// ```
pub fn list_to_json(tasks: List(Task)) -> String {
  array(tasks, task_to_json_object)
  |> to_string
}

fn task_to_json_object(task: Task) -> Json {
  object([
    #("id", int(task.id)),
    #("title", string(task.title)),
    #("description", json_option_string(task.description)),
    #("completed", bool(task.completed)),
    #("priority", int(task.priority)),
    #("due_date", json_option_string(task.due_date)),
    #("position", int(task.position)),
    #("project_id", json_option_int(task.project_id)),
    #("created_at", string(task.created_at)),
    #("updated_at", string(task.updated_at)),
  ])
}

fn json_option_string(opt: Option(String)) -> Json {
  case opt {
    Some(value) -> string(value)
    None -> null()
  }
}

fn json_option_int(opt: Option(Int)) -> Json {
  case opt {
    Some(value) -> int(value)
    None -> null()
  }
}
