//// Example for the doc of `transaction.get_cookie_value`.

import dream/http/transaction.{get_cookie_value, simple_cookie}

pub fn theme_cookie_value() -> String {
  let cookie = simple_cookie("theme", "dark")
  // "dark"
  get_cookie_value(cookie)
}
