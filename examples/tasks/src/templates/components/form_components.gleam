//// Form composition helpers

import gleam/int.{to_string}
import gleam/string.{join}
import templates/elements/button
import templates/elements/checkbox
import templates/elements/input
import templates/elements/option_item
import templates/elements/select
import templates/elements/textarea

/// Render the text field for the task page.
///
/// ```gleam
/// import templates/components/form_components.{create_text_field}
///
/// pub fn render_example() {
///   create_text_field("item-7", "Alex", "Title", "Next step")
/// }
/// ```
pub fn create_text_field(
  id: String,
  name: String,
  label: String,
  value: String,
) -> String {
  input.render(
    input_id: id,
    input_name: name,
    input_type: "text",
    input_value: value,
    label_text: label,
    placeholder: "",
    attributes: "",
  )
}

/// Render the date field for the task page.
///
/// ```gleam
/// import templates/components/form_components.{create_date_field}
///
/// pub fn render_example() {
///   create_date_field("item-7", "Alex", "Title", "Next step")
/// }
/// ```
pub fn create_date_field(
  id: String,
  name: String,
  label: String,
  value: String,
) -> String {
  input.render(
    input_id: id,
    input_name: name,
    input_type: "date",
    input_value: value,
    label_text: label,
    placeholder: "",
    attributes: "",
  )
}

/// Render the text area for the task page.
///
/// ```gleam
/// import templates/components/form_components.{create_text_area}
///
/// pub fn render_example() {
///   create_text_area("item-7", "Alex", "Title", "Next step")
/// }
/// ```
pub fn create_text_area(
  id: String,
  name: String,
  label: String,
  value: String,
) -> String {
  textarea.render(
    textarea_id: id,
    textarea_name: name,
    textarea_value: value,
    label_text: label,
    placeholder: "",
    attributes: "",
  )
}

/// Render the checkbox field for the task page.
///
/// ```gleam
/// import templates/components/form_components.{create_checkbox_field}
///
/// pub fn render_example() {
///   create_checkbox_field("item-7", "Alex", "Title", True)
/// }
/// ```
pub fn create_checkbox_field(
  id: String,
  name: String,
  label: String,
  is_checked: Bool,
) -> String {
  let checked_attr = case is_checked {
    True -> "checked"
    False -> ""
  }
  checkbox.render(
    checkbox_id: id,
    checkbox_name: name,
    label_text: label,
    checked_attr: checked_attr,
    attributes: "",
  )
}

/// Render the priority select for the task page.
///
/// ```gleam
/// import templates/components/form_components.{create_priority_select}
///
/// pub fn render_example() {
///   create_priority_select("item-7", "Alex", 7)
/// }
/// ```
pub fn create_priority_select(
  id: String,
  name: String,
  current: Int,
) -> String {
  let options = [
    #(1, "Urgent"),
    #(2, "High"),
    #(3, "Normal"),
    #(4, "Low"),
  ]

  let options_html =
    options
    |> apply_to_list(fn(opt) {
      let #(value, label) = opt
      let selected_attr = case value == current {
        True -> "selected"
        False -> ""
      }
      option_item.render(
        option_value: to_string(value),
        option_label: label,
        selected_attr: selected_attr,
      )
    })
    |> join("")

  select.render(
    select_id: id,
    select_name: name,
    label_text: "Priority",
    options_html: options_html,
  )
}

/// Render the submit button for the task page.
///
/// ```gleam
/// import templates/components/form_components.{create_submit_button}
///
/// pub fn render_example() {
///   create_submit_button("item-7", "Hello")
/// }
/// ```
pub fn create_submit_button(id: String, text: String) -> String {
  button.render(
    button_id: id,
    button_type: "submit",
    button_text: text,
    attributes: "",
  )
}

/// Render the regular button for the task page.
///
/// ```gleam
/// import templates/components/form_components.{create_regular_button}
///
/// pub fn render_example() {
///   create_regular_button("item-7", "Hello")
/// }
/// ```
pub fn create_regular_button(id: String, text: String) -> String {
  button.render(
    button_id: id,
    button_type: "button",
    button_text: text,
    attributes: "",
  )
}

// Helper to map over lists
fn apply_to_list(list: List(a), f: fn(a) -> b) -> List(b) {
  case list {
    [] -> []
    [head, ..tail] -> [f(head), ..apply_to_list(tail, f)]
  }
}
