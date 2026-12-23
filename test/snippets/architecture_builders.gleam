//// Architecture reference: the builder pattern
////
//// The server, the router and the HTTP client all use the same builder
//// pattern.

import dream/context.{type EmptyContext}
import dream/dream.{type Dream}
import dream/http/request.{type Request, Get}
import dream/http/response.{type Response, create_text_response}
import dream/http/status.{ok}
import dream/router.{type EmptyServices, type Router, route}
import dream/servers/mist/server.{bind, router, server}
import dream_http_client/client.{
  type ClientRequest, type HttpResponse, type SendError, host, method, new, path,
  scheme, send, timeout,
}
import gleam/http.{Https}
import mist.{type Builder, type Connection, type ResponseData}

// Server
pub fn create_server() -> Dream(
  Builder(Connection, ResponseData),
  EmptyContext,
  EmptyServices,
  Router(EmptyContext, EmptyServices),
) {
  server()
  |> router(create_router())
  |> bind("localhost")
}

// Router
pub fn create_router() -> Router(EmptyContext, EmptyServices) {
  router.router()
  |> route(method: Get, path: "/", controller: show_home, middleware: [])
  |> route(method: Get, path: "/about", controller: show_about, middleware: [])
}

// HTTP client
pub fn create_users_request() -> ClientRequest {
  new()
  |> method(http.Get)
  |> scheme(Https)
  |> host("api.example.com")
  |> path("/users")
  |> timeout(5000)
}

pub fn fetch_users() -> Result(HttpResponse, SendError) {
  create_users_request()
  |> send()
}

fn show_home(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_text_response(ok, "Home")
}

fn show_about(
  _request: Request,
  _context: EmptyContext,
  _services: EmptyServices,
) -> Response {
  create_text_response(ok, "About")
}
