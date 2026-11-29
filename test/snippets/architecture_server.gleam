//// Architecture reference: the server
//// A server for an app with its own context and services.

import dream/dream.{type Dream}
import dream/router.{type Router}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import gleam/option.{None}
import mist.{type Builder, type Connection, type ResponseData}
import snippets/architecture_server/context.{type MyContext, MyContext}
import snippets/architecture_server/routes.{create_router}
import snippets/architecture_server/services.{type Services, initialize_services}

pub fn create_custom_server() -> Dream(
  Builder(Connection, ResponseData),
  MyContext,
  Services,
  Router(MyContext, Services),
) {
  server()
  |> context(MyContext(request_id: "", user: None))
  |> services(initialize_services())
  |> router(create_router())
  |> bind("localhost")
}

pub fn main() {
  create_custom_server()
  |> listen(3000)
}
