//// Examples for the doc comments of the `dream/dream` functions.

import dream/dream.{
  parse_cookie_string, parse_cookies_from_headers, route_request,
}
import dream/http/cookie.{type Cookie}
import dream/http/header.{Header}
import dream/http/request.{type Request}
import dream/http/response.{type Response}
import mist.{type Connection, type ResponseData}

pub fn raw_server(app) -> mist.Builder(Connection, ResponseData) {
  // You must explicitly acknowledge the risks
  let mist_server = dream.get_server(app, risks_understood: True)
  // Now you have raw Mist types - your code is coupled to Mist
  mist_server
}

pub fn handle(
  app_router,
  incoming_request: Request,
  request_context,
  app_services,
) -> Response {
  // Internal use - normally called by the request handler
  let response =
    route_request(app_router, incoming_request, request_context, app_services)
  response
}

pub fn request_cookies() -> List(Cookie) {
  let headers = [
    Header("Content-Type", "application/json"),
    Header("Cookie", "session=abc123; theme=dark"),
  ]

  let cookies = parse_cookies_from_headers(headers)
  // Returns: [
  //   Cookie(name: "session", value: "abc123", ...),
  //   Cookie(name: "theme", value: "dark", ...)
  // ]
  cookies
}

pub fn cookie_string_cookies() -> List(Cookie) {
  let cookie_header = "session=abc123; theme=dark; lang=en"
  let cookies = parse_cookie_string(cookie_header)
  // Returns: [
  //   simple_cookie("session", "abc123"),
  //   simple_cookie("theme", "dark"),
  //   simple_cookie("lang", "en")
  // ]
  cookies
}
