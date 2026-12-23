//// Upgrading to Dream 3: the property readers start with `get_`.

import dream/http/api.{
  type Cookie, type Header, get_cookie_value_by_name, get_header_name,
  get_header_value, get_optional_field,
}
import dream/http/error.{type Error, get_error_message}
import gleam/option.{type Option}

pub type Parts {
  Parts(
    theme: Option(String),
    header_name: String,
    header_value: String,
    note: Option(String),
    message: String,
  )
}

pub fn read_parts(
  cookies: List(Cookie),
  header: Header,
  form: List(#(String, String)),
  failure: Error,
) -> Parts {
  let theme = get_cookie_value_by_name(cookies, "theme")
  let header_name = get_header_name(header)
  let header_value = get_header_value(header)
  let note = get_optional_field(form, "note")
  let message = get_error_message(failure)
  Parts(theme:, header_name:, header_value:, note:, message:)
}
