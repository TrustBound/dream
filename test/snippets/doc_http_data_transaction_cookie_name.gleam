//// Example for the doc of `transaction.get_cookie_name`.

import dream/http/transaction.{get_cookie_name, simple_cookie}

pub fn theme_cookie_name() -> String {
  let cookie = simple_cookie("theme", "dark")
  // "theme"
  get_cookie_name(cookie)
}
