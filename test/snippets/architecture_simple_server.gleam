//// Architecture reference: the server, for a simple app

import dream/context.{type EmptyContext}
import dream/dream.{type Dream}
import dream/router.{type EmptyServices, type Router}
import dream/servers/mist/server.{bind, router, server}
import mist.{type Builder, type Connection, type ResponseData}
import snippets/architecture_server/routes.{create_router}

pub fn create_simple_server() -> Dream(
  Builder(Connection, ResponseData),
  EmptyContext,
  EmptyServices,
  Router(EmptyContext, EmptyServices),
) {
  server()
  |> router(create_router())
  |> bind("localhost")
}
