//// Task composition - calls task templates

import gleam/int.{to_string}
import gleam/option.{type Option, None, Some, unwrap}
import gleam/string.{join}
import templates/components/form_components.{
  create_date_field, create_priority_select, create_text_area, create_text_field,
}
import templates/components/tag_components.{create_tag_list}
import templates/components/task_card
import templates/components/task_edit_form
import templates/components/task_editor
import templates/components/task_form
import templates/components/task_list
import templates/elements/button
import templates/elements/checkbox
import templates/elements/date_display
import templates/elements/icon
import templates/elements/input
import templates/elements/list_item
import templates/elements/priority_badge
import templates/elements/textarea
import types/tag.{type Tag}
import types/task.{type Task}
import utilities/html_helpers.{
  create_htmx_attribute, create_htmx_vals, join_attributes,
}

/// Render the task card for the task page.
///
/// ```gleam
/// import templates/components/task_components.{create_task_card}
///
/// pub fn render_example(task, tags) {
///   create_task_card(task, tags)
/// }
/// ```
pub fn create_task_card(task: Task, tags: List(Tag)) -> String {
  let task_id = to_string(task.id)

  // Double-click is now handled via onclick in template
  let card_attrs = ""

  let checked_attr = get_checked_attribute(task)

  let checkbox_attrs =
    join_attributes([
      create_htmx_attribute("post", "/tasks/" <> task_id <> "/toggle"),
      create_htmx_attribute("target", "closest article"),
      create_htmx_attribute("swap", "outerHTML"),
    ])

  let checkbox_html =
    checkbox.render(
      checkbox_id: "checkbox-" <> task_id,
      checkbox_name: "completed",
      label_text: "",
      checked_attr: checked_attr,
      attributes: checkbox_attrs,
    )

  let priority_text = get_priority_class(task)
  let priority_badge_html = priority_badge.render(badge_text: priority_text)

  let due_date_html = case task.due_date {
    Some(date) -> {
      let icon_html = icon.render(icon_name: "calendar")
      date_display.render(icon_html: icon_html, date_text: date)
    }
    None -> ""
  }

  let tags_html = create_tag_list(tags)

  let edit_btn_attrs =
    join_attributes([
      create_htmx_attribute("get", "/tasks/" <> task_id <> "/edit"),
      create_htmx_attribute("target", "closest article"),
      create_htmx_attribute("swap", "outerHTML"),
    ])

  let edit_btn =
    button.render(
      button_id: "edit-" <> task_id,
      button_type: "button",
      button_text: "Edit",
      attributes: edit_btn_attrs,
    )

  let delete_btn_attrs =
    join_attributes([
      create_htmx_attribute("delete", "/tasks/" <> task_id),
      create_htmx_attribute("target", "closest article"),
      create_htmx_attribute("swap", "outerHTML"),
      create_htmx_attribute("confirm", "Delete this task?"),
    ])

  let delete_btn =
    button.render(
      button_id: "delete-" <> task_id,
      button_type: "button",
      button_text: "Delete",
      attributes: delete_btn_attrs,
    )

  task_card.render(
    task_id: task_id,
    attributes: card_attrs,
    checkbox_html: checkbox_html,
    title: task.title,
    priority_badge: priority_badge_html,
    due_date_html: due_date_html,
    tags_html: tags_html,
    edit_button: edit_btn,
    delete_button: delete_btn,
  )
}

/// Render the task list for the task page.
///
/// ```gleam
/// import templates/components/task_components.{create_task_list}
///
/// pub fn render_example(tasks, tags_by_task) {
///   create_task_list(tasks, tags_by_task)
/// }
/// ```
pub fn create_task_list(
  tasks: List(Task),
  tags_by_task: List(#(Int, List(Tag))),
) -> String {
  let items =
    tasks
    |> apply_to_list(fn(task) {
      let task_tags = find_tags_for_task(task.id, tags_by_task)
      let card = create_task_card(task, task_tags)
      list_item.render(item_content: card)
    })
    |> join("\n")

  task_list.render(list_items: items)
}

/// Render the task form for the task page.
///
/// ```gleam
/// import templates/components/task_components.{create_task_form}
///
/// pub fn render_example(task) {
///   create_task_form(task)
/// }
/// ```
pub fn create_task_form(task: Option(Task)) -> String {
  case task {
    Some(t) -> create_edit_form(t)
    None -> create_form()
  }
}

/// Render the task editor for the task page.
///
/// ```gleam
/// import templates/components/task_components.{create_task_editor}
///
/// pub fn render_example(task, tags) {
///   create_task_editor(task, tags)
/// }
/// ```
pub fn create_task_editor(task: Task, _tags: List(Tag)) -> String {
  let task_id = to_string(task.id)

  let editor_attrs = ""

  // Checkbox (disabled during editing)
  let checkbox_html =
    checkbox.render(
      checkbox_id: "checkbox-" <> task_id,
      checkbox_name: "completed",
      label_text: "",
      checked_attr: case task.completed {
        True -> "checked"
        False -> ""
      },
      attributes: "disabled",
    )

  // Title input with auto-save
  let title_attrs =
    join_attributes([
      create_htmx_attribute("post", "/tasks/" <> task_id <> "/update-field"),
      create_htmx_attribute("trigger", "input changed delay:500ms"),
      create_htmx_vals("{\"field\": \"title\"}"),
      create_htmx_attribute("swap", "none"),
      // htmx focuses it after the swap, so the title can be typed at once
      "autofocus",
    ])

  let title_input_html =
    input.render(
      input_id: "title-" <> task_id,
      input_name: "title",
      input_type: "text",
      input_value: task.title,
      label_text: "",
      placeholder: "Task Title Here",
      attributes: title_attrs,
    )

  // Description textarea with auto-save
  let description_value = unwrap(task.description, "")
  let description_attrs =
    join_attributes([
      create_htmx_attribute("post", "/tasks/" <> task_id <> "/update-field"),
      create_htmx_attribute("trigger", "input changed delay:500ms"),
      create_htmx_vals("{\"field\": \"description\"}"),
      create_htmx_attribute("swap", "none"),
    ])

  let description_textarea_html =
    textarea.render(
      textarea_id: "description-" <> task_id,
      textarea_name: "description",
      textarea_value: description_value,
      label_text: "",
      placeholder: "Description Can be typed here",
      attributes: description_attrs,
    )

  // Due date input with auto-save
  let due_date_value = unwrap(task.due_date, "")
  let due_date_attrs =
    join_attributes([
      create_htmx_attribute("post", "/tasks/" <> task_id <> "/update-field"),
      create_htmx_attribute("trigger", "change delay:500ms"),
      create_htmx_vals("{\"field\": \"due_date\"}"),
      create_htmx_attribute("swap", "none"),
    ])

  let due_date_input_html =
    input.render(
      input_id: "due-date-" <> task_id,
      input_name: "due_date",
      input_type: "date",
      input_value: due_date_value,
      label_text: "",
      placeholder: "",
      attributes: due_date_attrs,
    )

  // Tag button
  let tag_button_attrs =
    join_attributes([
      create_htmx_attribute("get", "/tasks/" <> task_id <> "/tags"),
      create_htmx_attribute("target", "#tag-selector-" <> task_id),
      create_htmx_attribute("swap", "innerHTML"),
    ])

  let tag_button_html =
    button.render(
      button_id: "tag-button-" <> task_id,
      button_type: "button",
      button_text: "Tags",
      attributes: tag_button_attrs,
    )

  let tag_selector_html = ""

  task_editor.render(
    task_id: task_id,
    attributes: editor_attrs,
    checkbox_html: checkbox_html,
    title_input_html: title_input_html,
    description_textarea_html: description_textarea_html,
    due_date_input_html: due_date_input_html,
    tag_button_html: tag_button_html,
    tag_selector_html: tag_selector_html,
  )
}

fn find_tags_for_task(
  task_id: Int,
  tags_by_task: List(#(Int, List(Tag))),
) -> List(Tag) {
  case tags_by_task {
    [] -> []
    [#(id, tags), ..rest] -> find_matching_tags(id, task_id, tags, rest)
  }
}

fn create_form() -> String {
  let title_field = create_text_field("title", "title", "Title", "")
  let description_field =
    create_text_area("description", "description", "Description", "")
  let priority_field = create_priority_select("priority", "priority", 3)
  let due_date_field = create_date_field("due_date", "due_date", "Due Date", "")

  let fields =
    title_field
    <> "\n"
    <> description_field
    <> "\n"
    <> priority_field
    <> "\n"
    <> due_date_field

  task_form.render(
    form_action: "/tasks",
    form_method: "post",
    form_target: "#task-list",
    form_swap: "beforeend",
    form_attrs: "hx-on::after-request=\"if(event.detail.successful) this.reset()\"",
    form_fields: fields,
    submit_text: "Add Task",
  )
}

fn create_edit_form(task: Task) -> String {
  let task_id = to_string(task.id)
  let title_value = task.title
  let description_value = unwrap(task.description, "")
  let due_date_value = unwrap(task.due_date, "")

  let title_field = create_text_field("title", "title", "Title", title_value)
  let description_field =
    create_text_area(
      "description",
      "description",
      "Description",
      description_value,
    )
  let priority_field =
    create_priority_select("priority", "priority", task.priority)
  let due_date_field =
    create_date_field("due_date", "due_date", "Due Date", due_date_value)

  let fields =
    title_field
    <> "\n"
    <> description_field
    <> "\n"
    <> priority_field
    <> "\n"
    <> due_date_field

  task_edit_form.render(
    task_id: task_id,
    form_action: "/tasks/" <> task_id <> ".htmx",
    form_fields: fields,
    submit_text: "Save",
  )
}

// Helper
fn apply_to_list(list: List(a), f: fn(a) -> b) -> List(b) {
  case list {
    [] -> []
    [head, ..tail] -> [f(head), ..apply_to_list(tail, f)]
  }
}

fn get_priority_class(task: Task) {
  case task.priority {
    1 -> "Urgent"
    2 -> "High"
    3 -> "Normal"
    4 -> "Low"
    _ -> "Normal"
  }
}

fn find_matching_tags(id, task_id: Int, tags, rest) {
  case id == task_id {
    True -> tags
    False -> find_tags_for_task(task_id, rest)
  }
}

fn get_checked_attribute(task: Task) {
  case task.completed {
    True -> "checked"
    False -> ""
  }
}
