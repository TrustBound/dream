//// Example for the doc of `cookie.get_cookie`.

import dream/http/cookie.{
  type Cookie, create_cookie, create_secure_cookie, get_cookie, get_cookie_value,
}
import gleam/option.{type Option, None, Some}

pub fn example_cookies() -> List(Cookie) {
  [
    create_cookie("theme", "dark"),
    create_secure_cookie("session_id", "abc123"),
  ]
}

pub fn session_value(cookies: List(Cookie)) -> String {
  case get_cookie(cookies, "session_id") {
    // "abc123"
    Some(session_cookie) -> get_cookie_value(session_cookie)
    None -> "no session"
  }
}

pub fn theme_cookie(cookies: List(Cookie)) -> Option(Cookie) {
  // Case-insensitive: Some(Cookie("theme", "dark", ...))
  get_cookie(cookies, "THEME")
}
