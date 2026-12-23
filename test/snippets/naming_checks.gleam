//// Naming conventions: Boolean Checks
////
//// `is_{adjective}` asks about a property of one value. `has_{noun}` asks
//// whether a collection or a value contains something.

import dream/http/api.{
  type Cookie, type Header, type Request, type Response, get_cookie, get_header,
  has_content_type, is_method,
}
import dream/http/request.{Post}
import gleam/option.{Some, is_some}

pub fn is_post(request: Request) -> Bool {
  is_method(request, Post)
}

pub fn is_secure(cookie: Cookie) -> Bool {
  cookie.secure
}

pub fn is_json(response: Response) -> Bool {
  response.content_type == Some("application/json; charset=utf-8")
}

pub fn has_json_body(request: Request) -> Bool {
  has_content_type(request, "application/json")
}

pub fn has_header(headers: List(Header), name: String) -> Bool {
  is_some(get_header(headers, name))
}

pub fn has_cookie(cookies: List(Cookie), name: String) -> Bool {
  is_some(get_cookie(cookies, name))
}
