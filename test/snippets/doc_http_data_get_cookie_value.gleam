//// Example for the doc of `cookie.get_cookie_value_by_name`.

import dream/http/cookie.{
  create_cookie, create_secure_cookie, get_cookie_value_by_name,
}
import gleam/option.{type Option}

pub fn lookups() -> #(Option(String), Option(String)) {
  let cookies = [
    create_cookie("theme", "dark"),
    create_secure_cookie("session_id", "abc123"),
  ]

  // Some("dark")
  let theme = get_cookie_value_by_name(cookies, "theme")
  // None
  let missing = get_cookie_value_by_name(cookies, "missing")
  #(theme, missing)
}
