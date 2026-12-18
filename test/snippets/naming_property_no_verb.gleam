//// Naming: a property reader with no verb. Do not write these: the names
//// below are the counterexample of `get_{noun}_{property}`.

import dream/http.{type Cookie, type Header}

pub fn cookie_name(cookie: Cookie) -> String {
  http.get_cookie_name(cookie)
}

pub fn header_value(header: Header) -> String {
  http.get_header_value(header)
}
