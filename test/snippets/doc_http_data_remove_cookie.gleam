//// Example for the doc of `cookie.remove_cookie`.

import dream/http/cookie.{
  type Cookie, Cookie, create_cookie, create_secure_cookie, remove_cookie,
}
import gleam/option.{Some}

pub fn without_theme() -> List(Cookie) {
  let cookies = [
    create_cookie("theme", "dark"),
    create_secure_cookie("session_id", "abc123"),
  ]

  // Remove theme cookie from list
  remove_cookie(cookies, "theme")
  // Result: [Cookie("session_id", "abc123", ...)]
}

pub fn expired_session() -> Cookie {
  // To delete in browser, set expired cookie:
  Cookie(
    ..create_secure_cookie("session_id", ""),
    // Expire immediately
    max_age: Some(0),
  )
}
