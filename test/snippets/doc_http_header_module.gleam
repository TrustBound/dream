import dream/http/header.{Header, add_header, get_header, set_header}

pub fn use_headers() {
  // Create headers
  let headers = [
    Header("Content-Type", "application/json"),
    Header("Cache-Control", "max-age=3600"),
  ]

  // Get a header value
  let content_type = get_header(headers, "content-type")
  // Some("application/json")

  // Set or replace a header
  let with_custom = set_header(headers, "X-Custom", "value")

  // Add a header without replacing
  let with_cookie = add_header(with_custom, "Set-Cookie", "session=abc")

  #(content_type, with_cookie)
}
