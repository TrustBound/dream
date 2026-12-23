//// Example for the doc of `transaction.get_header_value`.

import dream/http/transaction.{Header, get_header_value}

pub fn content_type_value() -> String {
  let header = Header("Content-Type", "text/html")
  // "text/html"
  get_header_value(header)
}
