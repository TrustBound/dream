//// Naming: a property reader with no verb. Do not write these: the names
//// below are the counterexample of `get_{noun}_{property}`.

import dream/http/api.{
  type Cookie, type Header, get_cookie_name, get_header_value,
}

pub fn cookie_name(cookie: Cookie) -> String {
  get_cookie_name(cookie)
}

pub fn header_value(header: Header) -> String {
  get_header_value(header)
}
