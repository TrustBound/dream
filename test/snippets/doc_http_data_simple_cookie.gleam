//// Example for the doc of `cookie.simple_cookie`.

import dream/http/cookie.{type Cookie, create_cookie}

pub fn preference_cookies() -> List(Cookie) {
  [
    // User preference cookie
    create_cookie("theme", "dark"),
    // Language preference
    create_cookie("lang", "en"),
  ]
}
