//// Upgrading to Dream 3: the property readers start with `get_`.

import dream/http.{type Cookie, type Header}
import dream/http/error.{type Error}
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
  let theme = http.get_cookie_value_by_name(cookies, "theme")
  let header_name = http.get_header_name(header)
  let header_value = http.get_header_value(header)
  let note = http.get_optional_field(form, "note")
  let message = error.get_error_message(failure)
  Parts(theme:, header_name:, header_value:, note:, message:)
}
