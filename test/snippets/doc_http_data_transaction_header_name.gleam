//// Example for the doc of `transaction.get_header_name`.

import dream/http/transaction.{Header, get_header_name}

pub fn content_type_name() -> String {
  let header = Header("Content-Type", "text/html")
  // "Content-Type"
  get_header_name(header)
}
