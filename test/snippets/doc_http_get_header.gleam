import dream/http/header.{Header, get_header}

pub fn look_up_headers() {
  let headers = [
    Header("Content-Type", "application/json"),
    Header("Cache-Control", "max-age=3600"),
  ]

  let content_type = get_header(headers, "content-type")
  // Some("application/json")
  let cache_control = get_header(headers, "CACHE-CONTROL")
  // Some("max-age=3600")
  let missing = get_header(headers, "X-Missing")
  // None

  #(content_type, cache_control, missing)
}
