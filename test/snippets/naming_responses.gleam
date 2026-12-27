//// Naming conventions: Response Builders
////
//// `{type}_response` makes a response of one content type.

import dream/http/api.{
  type Response, create_empty_response, create_html_response,
  create_json_response, create_redirect_response, create_text_response,
  no_content, ok, see_other,
}

pub fn example_responses() -> List(Response) {
  let text = create_text_response(ok, "Hello")
  let json = create_json_response(ok, "{\"message\":\"Hello\"}")
  let html = create_html_response(ok, "<h1>Hello</h1>")
  let redirect = create_redirect_response(see_other, "/login")
  let empty = create_empty_response(no_content)
  [text, json, html, redirect, empty]
}
