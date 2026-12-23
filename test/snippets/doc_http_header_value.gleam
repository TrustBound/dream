import dream/http/header.{Header, get_header_value}

pub fn content_type_value() -> String {
  let content_type = Header("Content-Type", "application/json")
  get_header_value(content_type)
  // "application/json"
}
