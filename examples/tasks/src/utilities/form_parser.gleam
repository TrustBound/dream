//// Form data parsing utilities
////
//// Parse URL-encoded form data from HTTP request bodies
////
//// Properly decodes URL-encoded values using gleam/uri

import gleam/int.{parse}
import gleam/option.{type Option, None, Some, then}
import gleam/string.{replace, split}
import gleam/uri.{percent_decode}

/// Parse URL-encoded form data from request body
/// Returns a list of key-value pairs
///
/// ```gleam
/// import utilities/form_parser.{parse_form_body}
///
/// pub fn preview() {
///   parse_form_body("Hello")
/// }
/// ```
pub fn parse_form_body(body: String) -> List(#(String, String)) {
  case body {
    "" -> []
    _ -> parse_form_pairs(split(body, "&"))
  }
}

/// Get a form field value by name
///
/// ```gleam
/// import utilities/form_parser.{get_form_field}
///
/// pub fn load_example(form_data) {
///   get_form_field(form_data, "Alex")
/// }
/// ```
pub fn get_form_field(
  form_data: List(#(String, String)),
  name: String,
) -> Option(String) {
  case form_data {
    [] -> None
    [#(key, value), ..rest] -> find_form_value(key, name, value, rest)
  }
}

/// Get a form field as an integer
///
/// ```gleam
/// import utilities/form_parser.{get_form_field_int}
///
/// pub fn load_example(form_data) {
///   get_form_field_int(form_data, "Alex")
/// }
/// ```
pub fn get_form_field_int(
  form_data: List(#(String, String)),
  name: String,
) -> Option(Int) {
  get_form_field(form_data, name)
  |> then(fn(value) {
    case parse(value) {
      Ok(int_value) -> Some(int_value)
      Error(Nil) -> None
    }
  })
}

/// Get a form field as an optional string (empty string becomes None)
///
/// ```gleam
/// import utilities/form_parser.{get_form_field_optional}
///
/// pub fn load_example(form_data) {
///   get_form_field_optional(form_data, "Alex")
/// }
/// ```
pub fn get_form_field_optional(
  form_data: List(#(String, String)),
  name: String,
) -> Option(String) {
  case get_form_field(form_data, name) {
    Some("") -> None
    Some(value) -> Some(value)
    None -> None
  }
}

fn parse_form_pairs(pairs: List(String)) -> List(#(String, String)) {
  case pairs {
    [] -> []
    [pair, ..rest] -> {
      parse_next_pair(pair, rest)
    }
  }
}

fn parse_form_pair(pair: String) -> Option(#(String, String)) {
  case split(pair, "=") {
    [key, value] ->
      Some(#(parse_url_component(key), parse_url_component(value)))
    [key] -> Some(#(parse_url_component(key), ""))
    _ -> None
  }
}

/// Decode a URL-encoded component (key or value)
///
/// Handles percent-encoded sequences (e.g., %20, %26) and plus signs (+ → space)
/// Falls back to original string if decoding fails
fn parse_url_component(component: String) -> String {
  // Replace + with space (form encoding convention)
  let with_spaces = replace(component, "+", " ")

  // Decode percent-encoded sequences
  case percent_decode(with_spaces) {
    Ok(decoded) -> decoded
    Error(Nil) -> with_spaces
  }
}

fn parse_next_pair(pair, rest) {
  case parse_form_pair(pair) {
    Some(kv) -> [kv, ..parse_form_pairs(rest)]
    None -> parse_form_pairs(rest)
  }
}

fn find_form_value(key, name: String, value, rest) {
  case key == name {
    True -> Some(value)
    False -> get_form_field(rest, name)
  }
}
