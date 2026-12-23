//// Tag view - presentation layer

import gleam/json.{type Json, array, int, null, object, string, to_string}
import gleam/option.{type Option, None, Some}
import templates/components/tag_components.{create_tag_badge, create_tag_list}
import types/tag.{type Tag}

/// Render tag badge
///
/// ```gleam
/// import views/tag_view.{badge}
///
/// pub fn render_example(tag) {
///   badge(tag)
/// }
/// ```
pub fn badge(tag: Tag) -> String {
  create_tag_badge(tag)
}

/// Render list of tag badges
///
/// ```gleam
/// import views/tag_view.{create_badge_list}
///
/// pub fn render_example(tags) {
///   create_badge_list(tags)
/// }
/// ```
pub fn create_badge_list(tags: List(Tag)) -> String {
  create_tag_list(tags)
}

/// Convert tag to JSON
///
/// ```gleam
/// import views/tag_view.{record_to_json}
///
/// pub fn render_example(tag) {
///   record_to_json(tag)
/// }
/// ```
pub fn record_to_json(tag: Tag) -> String {
  object([
    #("id", int(tag.id)),
    #("name", string(tag.name)),
    #("color", json_option_string(tag.color)),
  ])
  |> to_string
}

/// Convert list of tags to JSON
///
/// ```gleam
/// import views/tag_view.{list_to_json}
///
/// pub fn render_example(tags) {
///   list_to_json(tags)
/// }
/// ```
pub fn list_to_json(tags: List(Tag)) -> String {
  array(tags, tag_to_json_object)
  |> to_string
}

fn tag_to_json_object(tag: Tag) -> Json {
  object([
    #("id", int(tag.id)),
    #("name", string(tag.name)),
    #("color", json_option_string(tag.color)),
  ])
}

fn json_option_string(opt: Option(String)) -> Json {
  case opt {
    Some(value) -> string(value)
    None -> null()
  }
}
