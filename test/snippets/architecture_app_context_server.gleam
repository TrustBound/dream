//// Architecture reference: the server, for an app that uses AppContext

import dream/context.{type AppContext, AppContext}
import dream/dream.{type Dream}
import dream/router.{type EmptyServices, type Router}
import dream/servers/mist/server.{context, router, server}
import mist.{type Builder, type Connection, type ResponseData}
import snippets/architecture_server/routes.{create_router}

pub fn create_app_context_server() -> Dream(
  Builder(Connection, ResponseData),
  AppContext,
  EmptyServices,
  Router(AppContext, EmptyServices),
) {
  server()
  |> context(AppContext(request_id: ""))
  |> router(create_router())
}
