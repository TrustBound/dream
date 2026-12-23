//// Example for the doc of `cookie.get_cookie_name`.

import dream/http/cookie.{create_cookie, get_cookie_name}

pub fn session_cookie_name() -> String {
  let session_cookie = create_cookie("session_id", "abc123")
  // Returns "session_id"
  get_cookie_name(session_cookie)
}
