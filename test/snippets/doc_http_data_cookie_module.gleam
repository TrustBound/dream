//// Example for the module doc of `dream/http/cookie`.

import dream/http/cookie.{
  type Cookie, create_cookie, create_secure_cookie, get_cookie_value_by_name,
}
import dream/http/request.{type Request}
import gleam/option.{None, Some}

pub fn new_cookies() -> List(Cookie) {
  [
    // Simple cookie
    create_cookie("theme", "dark"),
    // Secure cookie (recommended for sensitive data)
    create_secure_cookie("session_id", "abc123"),
  ]
}

pub fn session_status(request: Request) -> String {
  // Get cookie from request
  case get_cookie_value_by_name(request.cookies, "session_id") {
    Some(id) -> "Session " <> id
    None -> "No session cookie"
  }
}
