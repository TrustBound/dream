//// Parameter validation and extraction utilities
////
//// Guide: [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html).
////
//// This module provides safe parameter extraction from HTTP requests,
//// returning Result types with `dream/http/error.Error` instead of crashing on missing or invalid data.
////
//// Use these helpers to validate path parameters, form data and JSON bodies
//// in controllers, then pipe the results through your business logic using
//// gleam/result.

import dream/http/error.{type Error, BadRequest}
import dream/http/request.{
  type Request, get_body_as_string, get_int_param, get_string_param,
}
import dream/http/validation.{type ValidationError, validate_json}
import gleam/dynamic/decode.{type Decoder}
import gleam/int.{parse}
import gleam/list.{key_find, map}
import gleam/option.{type Option, None, Some, from_result}
import gleam/result
import gleam/string.{join, replace, split, split_once}
import gleam/uri.{percent_decode}

/// Require a path parameter as an integer
///
/// Returns a Result with `BadRequest` if the parameter is missing
/// or cannot be converted to an integer.
///
/// ## Examples
///
/// ### Require an integer parameter <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_require_int.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `params.require_int`.
///
/// import dream/http/error.{type Error}
/// import dream/http/params.{require_int}
/// import dream/http/request.{type Request}
/// import gleam/int.{to_string}
/// import gleam/result.{try}
///
/// pub fn user_path(request: Request) -> Result(String, Error) {
///   // Using with gleam/result pipeline
///   use id <- try(require_int(request, "id"))
///   // ... rest of logic with id : Int
///   Ok("/users/" <> to_string(id))
/// }
/// ```
///
/// Guide: [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html).
pub fn require_int(request: Request, name: String) -> Result(Int, Error) {
  get_int_param(request, name)
}

/// Require a path parameter as a string
///
/// Returns a Result with `BadRequest` if the parameter is missing.
///
/// ## Examples
///
/// ### Require a string parameter <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_require_string.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `params.require_string`.
///
/// import dream/http/error.{type Error}
/// import dream/http/params.{require_string}
/// import dream/http/request.{type Request}
/// import gleam/result.{try}
///
/// pub fn greeting(request: Request) -> Result(String, Error) {
///   use name <- try(require_string(request, "name"))
///   // ... rest of logic with name : String
///   Ok("Hello, " <> name)
/// }
/// ```
pub fn require_string(request: Request, name: String) -> Result(String, Error) {
  get_string_param(request, name)
}

/// Require and parse form data from request body
///
/// Returns a Result containing the parsed form data as key-value pairs.
/// Returns `BadRequest("Request body is not text")` when the body is not
/// valid UTF-8, and `BadRequest("Request body is empty")` when the body is
/// empty. A `Stream` body is read to the end first. Each pair is split at its
/// first `=`: the key is the text before it and the value is all the text
/// after it, so `token=a=b` gives `#("token", "a=b")`. A pair with no `=`
/// gives an empty value. An empty pair, from `a=1&&b=2` or a trailing `&`,
/// is skipped.
///
/// ## Examples
///
/// ### Require form data <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_require_form.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the docs of `params.require_form` and `params.require_field`.
///
/// import dream/http/error.{type Error}
/// import dream/http/params.{require_field, require_form}
/// import dream/http/request.{type Request}
/// import gleam/result.{try}
///
/// pub fn task_title(request: Request) -> Result(String, Error) {
///   use form <- try(require_form(request))
///   use title <- try(require_field(form, "title"))
///   Ok(title)
/// }
/// ```
///
/// Guide: [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html).
pub fn require_form(
  request: Request,
) -> Result(List(#(String, String)), Error) {
  use body <- result.try(require_text_body(request))
  case body {
    "" -> Error(BadRequest("Request body is empty"))
    _ -> Ok(parse_form_pairs(split(body, "&")))
  }
}

/// Require a JSON body and decode it
///
/// Reads the body as text, parses it as JSON, and runs `decoder` on the
/// result, so a controller gets typed data or one `BadRequest` it can send
/// back. Each step that fails gives `BadRequest` with the reason:
///
/// - The body is not valid UTF-8: `"Request body is not text"`
/// - The body is not JSON: the parse message from `validate_json`, for
///   example `"Unexpected end of JSON input"`
/// - A field is missing or has the wrong type: the decode message from
///   `validate_json`, for example `"Expected Int but found String at priority"`.
///   When more than one field fails, the messages are joined with `"; "`, in
///   the order of the decoder.
///
/// A `Stream` body is read to the end first. Use `validation.validate_json`
/// directly when you need the separate `field`, `expected` and `found`
/// values of a `ValidationError`.
///
/// ## Examples
///
/// ### Require a JSON body <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_require_json.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc comment of `params.require_json`.
///
/// import dream/http/error.{type Error}
/// import dream/http/params.{require_json}
/// import dream/http/request.{type Request}
/// import gleam/dynamic/decode.{type Decoder, field, int, string, success}
/// import gleam/result.{try}
///
/// pub type NewTask {
///   NewTask(title: String, priority: Int)
/// }
///
/// pub fn read_task(request: Request) -> Result(NewTask, Error) {
///   use task <- try(require_json(request, new_task_decoder()))
///   Ok(task)
/// }
///
/// fn new_task_decoder() -> Decoder(NewTask) {
///   use title <- field("title", string)
///   use priority <- field("priority", int)
///   success(NewTask(title: title, priority: priority))
/// }
/// ```
///
/// Guide: [Read request data safely](https://hexdocs.pm/dream/3.0.0/guides/request-data.html).
pub fn require_json(
  request: Request,
  decoder: Decoder(decoded),
) -> Result(decoded, Error) {
  use body <- result.try(require_text_body(request))
  validate_json(body, decoder)
  |> result.map_error(validation_error_to_bad_request)
}

/// Require a field from form data
///
/// Returns an error if the field is missing or empty.
///
/// ## Examples
///
/// ### Require a form field <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_require_form.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the docs of `params.require_form` and `params.require_field`.
///
/// import dream/http/error.{type Error}
/// import dream/http/params.{require_field, require_form}
/// import dream/http/request.{type Request}
/// import gleam/result.{try}
///
/// pub fn task_title(request: Request) -> Result(String, Error) {
///   use form <- try(require_form(request))
///   use title <- try(require_field(form, "title"))
///   Ok(title)
/// }
/// ```
pub fn require_field(
  form: List(#(String, String)),
  name: String,
) -> Result(String, Error) {
  case get_form_field(form, name) {
    Some("") -> Error(BadRequest("Field '" <> name <> "' cannot be empty"))
    Some(value) -> Ok(value)
    None -> Error(BadRequest("Missing required field: " <> name))
  }
}

/// Require a field from form data as an integer
///
/// Returns an error if the field is missing, empty, or not a valid integer.
///
/// ## Examples
///
/// ### Require an integer field <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_require_field_int.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `params.require_field_int`.
///
/// import dream/http/error.{type Error}
/// import dream/http/params.{require_field_int, require_form}
/// import dream/http/request.{type Request}
/// import gleam/result.{try}
///
/// pub fn task_priority(request: Request) -> Result(Int, Error) {
///   use form <- try(require_form(request))
///   use priority <- try(require_field_int(form, "priority"))
///   Ok(priority)
/// }
/// ```
pub fn require_field_int(
  form: List(#(String, String)),
  name: String,
) -> Result(Int, Error) {
  let result = {
    use value <- result.try(require_field(form, name))
    parse_int_field(value, name)
  }
  result
}

/// Extract an optional field from form data
///
/// Returns None if the field is missing or empty, Some(value) otherwise.
/// This never returns an error - use this for truly optional fields.
///
/// ## Examples
///
/// ### Read an optional field <a href="https://github.com/TrustBound/dream/blob/3.0.0/test/snippets/doc_http_data_field_optional.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// //// Example for the doc of `params.get_optional_field`.
///
/// import dream/http/params.{get_optional_field}
/// import gleam/option.{type Option}
///
/// pub fn task_description(form: List(#(String, String))) -> Option(String) {
///   let description = get_optional_field(form, "description")
///   description
/// }
/// ```
pub fn get_optional_field(
  form: List(#(String, String)),
  name: String,
) -> Option(String) {
  case get_form_field(form, name) {
    Some("") -> None
    Some(value) -> Some(value)
    None -> None
  }
}

fn require_text_body(request: Request) -> Result(String, Error) {
  get_body_as_string(request)
  |> result.map_error(body_error_to_bad_request)
}

/// Joins the message of each validation error with "; ", in the order of
/// the decoder.
fn validation_error_to_bad_request(
  validation_errors: List(ValidationError),
) -> Error {
  validation_errors
  |> map(format_validation_error)
  |> join("; ")
  |> BadRequest
}

fn format_validation_error(validation_error: ValidationError) -> String {
  validation_error.message
}

fn parse_int_field(value: String, name: String) -> Result(Int, Error) {
  case parse(value) {
    Ok(number) -> Ok(number)
    Error(Nil) -> Error(BadRequest("Field '" <> name <> "' must be an integer"))
  }
}

// Internal form parsing utilities

fn parse_form_pairs(pairs: List(String)) -> List(#(String, String)) {
  case pairs {
    [] -> []
    [pair, ..rest] -> {
      let rest_parsed = parse_form_pairs(rest)
      add_parsed_pair(pair, rest_parsed)
    }
  }
}

fn add_parsed_pair(
  pair: String,
  rest_parsed: List(#(String, String)),
) -> List(#(String, String)) {
  case parse_form_pair(pair) {
    Some(key_value) -> [key_value, ..rest_parsed]
    None -> rest_parsed
  }
}

fn parse_form_pair(pair: String) -> option.Option(#(String, String)) {
  case pair {
    "" -> None
    _ -> Some(split_form_pair(pair))
  }
}

fn split_form_pair(pair: String) -> #(String, String) {
  case split_once(pair, "=") {
    Ok(#(key, value)) -> {
      let decoded_key = parse_url_component(key)
      let decoded_value = parse_url_component(value)
      #(decoded_key, decoded_value)
    }
    Error(Nil) -> {
      let decoded_key = parse_url_component(pair)
      #(decoded_key, "")
    }
  }
}

fn parse_url_component(component: String) -> String {
  // Replace + with space (form encoding convention)
  let with_spaces = replace(component, "+", " ")

  // Decode percent-encoded sequences
  case percent_decode(with_spaces) {
    Ok(decoded) -> decoded
    Error(Nil) -> with_spaces
  }
}

fn get_form_field(
  form_data: List(#(String, String)),
  name: String,
) -> option.Option(String) {
  key_find(form_data, name)
  |> from_result
}

fn body_error_to_bad_request(reason: request.BodyTextError) -> Error {
  case reason {
    request.InvalidUtf8 -> BadRequest("Request body is not text")
    request.ReadFailed(request.MalformedBody) ->
      BadRequest("Could not read the complete request body")
  }
}
