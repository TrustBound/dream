//// HTML attribute helpers for consistent and type-safe attribute generation

import gleam/list.{filter}
import gleam/string.{join}

/// Generate an HTMX attribute string with double quotes
/// Example: htmx_attribute("get", "/tasks/1") -> "hx-get=\"/tasks/1\""
///
/// ```gleam
/// import utilities/html_helpers.{create_htmx_attribute}
///
/// pub fn preview() {
///   create_htmx_attribute("required", "Next step")
/// }
/// ```
pub fn create_htmx_attribute(attr: String, value: String) -> String {
  "hx-" <> attr <> "=\"" <> value <> "\""
}

/// Generate an HTMX vals attribute with single quotes (for JSON compatibility)
/// Example: htmx_vals("{\"id\": 1}") -> "hx-vals='{\"id\": 1}'"
///
/// ```gleam
/// import utilities/html_helpers.{create_htmx_vals}
///
/// pub fn preview() {
///   create_htmx_vals("{}")
/// }
/// ```
pub fn create_htmx_vals(json: String) -> String {
  "hx-vals='" <> json <> "'"
}

/// Generate a regular HTML attribute string
/// Example: attr("class", "active") -> "class=\"active\""
///
/// ```gleam
/// import utilities/html_helpers.{attr}
///
/// pub fn preview() {
///   attr("Alex", "Next step")
/// }
/// ```
pub fn attr(name: String, value: String) -> String {
  name <> "=\"" <> value <> "\""
}

/// Join a list of attribute strings, filtering out empty strings
/// Example: join_attributes(["class=\"foo\"", "", "id=\"bar\""]) -> "class=\"foo\" id=\"bar\""
///
/// ```gleam
/// import utilities/html_helpers.{join_attributes}
///
/// pub fn preview() {
///   join_attributes(["required"])
/// }
/// ```
pub fn join_attributes(attrs: List(String)) -> String {
  attrs
  |> filter(fn(a) { a != "" })
  |> join(" ")
}
