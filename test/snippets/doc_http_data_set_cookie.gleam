//// Example for the doc of `cookie.set_cookie`.

import dream/http/cookie.{
  type Cookie, create_cookie, create_secure_cookie, set_cookie,
}

pub fn updated_cookies() -> List(Cookie) {
  let cookies = [create_cookie("theme", "light")]

  // Replace existing cookie
  let updated = set_cookie(cookies, create_cookie("theme", "dark"))
  // Result: [Cookie("theme", "dark", ...)]

  // Add new cookie
  let with_session =
    set_cookie(updated, create_secure_cookie("session_id", "abc123"))
  // Result: [
  //   Cookie("session_id", "abc123", ...),
  //   Cookie("theme", "dark", ...)
  // ]
  with_session
}
