//// Example for the doc of `cookie.Cookie`.

import dream/http/cookie.{type Cookie, Cookie, Strict, create_secure_cookie}
import gleam/option.{None, Some}

pub fn builder_cookie() -> Cookie {
  // Using builder (recommended)
  create_secure_cookie("auth_token", "xyz789")
}

pub fn manual_cookie() -> Cookie {
  // Constructing manually
  Cookie(
    name: "auth_token",
    value: "xyz789",
    expires: None,
    // 1 hour
    max_age: Some(3600),
    domain: None,
    path: Some("/"),
    secure: True,
    http_only: True,
    same_site: Some(Strict),
  )
}
