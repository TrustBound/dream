//// Examples for the doc comments of the `dream/dream` functions.

import dream/context.{type EmptyContext}
import dream/dream.{
  RisksUnderstood, get_bind_interface, get_context, get_max_body_size,
  get_router, get_server, get_services, parse_cookie_string,
  parse_cookies_from_headers, route_request,
}
import dream/http/cookie.{type Cookie}
import dream/http/header.{Header}
import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{ok}
import dream/router.{type EmptyServices, type Router, route}
import dream/servers/mist/server.{
  bind, context, router, server, services, set_max_body_size,
}
import gleam/option.{type Option, None, Some}
import mist.{type Builder, type Connection, type ResponseData}

pub type MyContext {
  MyContext(user: Option(String))
}

pub type MyServices {
  MyServices(database_url: String)
}

pub fn my_router() {
  router.router()
  |> route(method: Get, path: "/", controller: home, middleware: [])
}

pub fn my_services() -> MyServices {
  MyServices(database_url: "postgres://localhost/app")
}

pub fn raw_server(app) -> Builder(Connection, ResponseData) {
  // You must explicitly acknowledge the risks
  let mist_server = get_server(app, risks_understood: RisksUnderstood)
  // Now you have raw Mist types - your code is coupled to Mist
  mist_server
}

pub fn configured_router() -> Router(EmptyContext, EmptyServices) {
  let app = server() |> router(my_router())
  // Returns the router; before router.router(), get_router returns NoRouter
  get_router(app)
}

pub fn configured_context() -> MyContext {
  let app = server() |> context(MyContext(user: None))
  let context = get_context(app)
  context
}

pub fn configured_services() -> MyServices {
  let app = server() |> services(my_services())
  // Returns my_services(); without services(), it returns EmptyServices
  get_services(app)
}

pub fn configured_max_body_size() -> Int {
  let app = server() |> set_max_body_size(5_000_000)
  get_max_body_size(app)
  // Returns 5_000_000
}

pub fn bind_status() -> String {
  let app = server() |> bind("0.0.0.0")
  case get_bind_interface(app) {
    Some(interface) -> "Will bind to " <> interface
    None -> "Will use the default interface"
  }
}

pub fn handle(
  my_router,
  incoming_request: Request,
  request_context,
  my_services,
) -> Response {
  // Internal use - normally called by the request handler
  let response =
    route_request(my_router, incoming_request, request_context, my_services)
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

fn home(_request, _context, _services) {
  create_text_response(ok, "Home")
}
