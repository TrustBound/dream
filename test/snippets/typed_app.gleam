//// Example for the doc comment of the `dream/dream.Dream` type, the server.

import dream/dream.{type Dream}
import dream/router.{type Router}
import dream/servers/mist/server.{context, router, server, services}
import gleam/option.{None}
import mist.{type Connection, type ResponseData}
import snippets/typed_app/context.{type MyContext, MyContext}
import snippets/typed_app/routes.{my_router}
import snippets/typed_app/services.{type Services, Services}

// Dream server with your types
pub fn create_server() -> Dream(
  mist.Builder(Connection, ResponseData),
  MyContext,
  Services,
  Router(MyContext, Services),
) {
  server()
  |> context(MyContext(request_id: "", user: None))
  |> services(Services(
    database_url: "postgres://localhost/app",
    cache_size: 100,
  ))
  |> router(my_router())
}
