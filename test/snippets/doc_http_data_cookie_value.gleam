//// Example for the doc of `cookie.get_cookie_value`.

import dream/http/cookie.{create_cookie, get_cookie_value}

pub fn session_cookie_value() -> String {
  let session_cookie = create_cookie("session_id", "abc123")
  // Returns "abc123"
  get_cookie_value(session_cookie)
}
