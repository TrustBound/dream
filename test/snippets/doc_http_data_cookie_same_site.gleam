//// Example for the doc of `cookie.SameSite`.

import dream/http/cookie.{type Cookie, Cookie, Lax, create_secure_cookie}
import gleam/option.{Some}

pub fn session_cookie() -> Cookie {
  Cookie(..create_secure_cookie("session", "abc123"), same_site: Some(Lax))
}
