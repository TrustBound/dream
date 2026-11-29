//// Architecture reference: the builder pattern
////
//// The server, the router and the HTTP client all use the same builder
//// pattern.

import dream/context.{type EmptyContext}
import dream/dream.{type Dream}
import dream/router.{type EmptyServices, type Router}
import dream/servers/mist/server.{bind, router, server}
import dream_http_client/client.{
  type ClientRequest, type HttpResponse, type SendError,
}
import gleam/http
import mist.{type Builder, type Connection, type ResponseData}
import snippets/architecture_builders/routes.{create_router}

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

// HTTP client
pub fn create_users_request() -> ClientRequest {
  client.new()
  |> client.method(http.Get)
  |> client.scheme(http.Https)
  |> client.host("api.example.com")
  |> client.path("/users")
  |> client.timeout(5000)
}

pub fn fetch_users() -> Result(HttpResponse, SendError) {
  create_users_request()
  |> client.send()
}
