//// Naming conventions: Retrieval
////
//// `get_{noun}` gets a part out of a value: an item from a collection by
//// a key, or one property of a single item.

import dream/http/api.{
  type Cookie, type Header, type Request, get_cookie, get_cookie_name,
  get_cookie_value, get_cookie_value_by_name, get_header, get_header_name,
  get_header_value, get_query_param,
}
import gleam/option.{type Option}

pub type RequestDetails {
  RequestDetails(
    content_type: Option(String),
    session: Option(Cookie),
    page: Option(String),
  )
}

pub fn summarize_request(request: Request) -> RequestDetails {
  let content_type = get_header(request.headers, "Content-Type")
  let session = get_cookie(request.cookies, "session")
  let page = get_query_param(request.query, "page")
  RequestDetails(content_type:, session:, page:)
}

pub fn list_names(cookie: Cookie, header: Header) -> List(String) {
  let cookie_name = get_cookie_name(cookie)
  let header_name = get_header_name(header)
  [cookie_name, header_name]
}

pub fn list_values(cookie: Cookie, header: Header) -> List(String) {
  let cookie_value = get_cookie_value(cookie)
  let header_value = get_header_value(header)
  [cookie_value, header_value]
}

pub fn read_session(
  cookie: Cookie,
  cookies: List(Cookie),
) -> #(String, Option(String)) {
  let value = get_cookie_value(cookie)
  let session = get_cookie_value_by_name(cookies, "session")
  #(value, session)
}
