//// Tag composition - calls tag templates

import gleam/int.{to_string}
import gleam/string.{join}
import templates/components/tag_list
import templates/components/tag_selector
import templates/elements/badge
import templates/elements/tag_button
import types/tag.{type Tag}
import utilities/html_helpers.{create_htmx_attribute, join_attributes}

/// Render the tag badge for the task page.
///
/// ```gleam
/// import templates/components/tag_components.{create_tag_badge}
///
/// pub fn render_example(tag) {
///   create_tag_badge(tag)
/// }
/// ```
pub fn create_tag_badge(tag: Tag) -> String {
  badge.render(badge_text: tag.name)
}

/// Render the tag list for the task page.
///
/// ```gleam
/// import templates/components/tag_components.{create_tag_list}
///
/// pub fn render_example(tags) {
///   create_tag_list(tags)
/// }
/// ```
pub fn create_tag_list(tags: List(Tag)) -> String {
  case tags {
    [] -> ""
    _ -> {
      let badges =
        tags
        |> apply_to_list(create_tag_badge)
        |> join(" ")
      tag_list.render(badges_html: badges)
    }
  }
}

/// Render the choices available when attaching tags to a task.
///
/// ```gleam
/// import templates/components/tag_components.{create_tag_selector_html}
///
/// pub fn render_example(tags) {
///   create_tag_selector_html(tags, 7)
/// }
/// ```
pub fn create_tag_selector_html(tags: List(Tag), task_id: Int) -> String {
  let task_id_str = to_string(task_id)
  let options =
    tags
    |> apply_to_list(fn(tag) {
      tag_button.render(
        task_id: task_id_str,
        tag_id: to_string(tag.id),
        tag_name: tag.name,
      )
    })
    |> join("")

  // Create tag form - creates tag and adds to task, then refreshes selector
  let create_form_attrs =
    join_attributes([
      create_htmx_attribute("post", "/tasks/" <> task_id_str <> "/tags/create"),
      create_htmx_attribute("target", "#tag-selector-" <> task_id_str),
      create_htmx_attribute("swap", "innerHTML"),
    ])

  let create_tag_form =
    "<form "
    <> create_form_attrs
    <> ">\n    <input type=\"text\" name=\"tag_name\" placeholder=\"New tag name\" required>\n    <button type=\"submit\">Create</button>\n  </form>"

  tag_selector.render(tag_buttons: options, create_tag_form: create_tag_form)
}

// Helper
fn apply_to_list(list: List(a), f: fn(a) -> b) -> List(b) {
  case list {
    [] -> []
    [head, ..tail] -> [f(head), ..apply_to_list(tail, f)]
  }
}
