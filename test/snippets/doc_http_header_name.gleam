import dream/http/header.{Header, get_header_name}

pub fn content_type_name() -> String {
  let content_type = Header("Content-Type", "application/json")
  get_header_name(content_type)
  // "Content-Type"
}
