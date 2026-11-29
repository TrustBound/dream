//// Doc comment example: dream/servers/mist/server.context, the entry point.

import dream/servers/mist/server.{context, listen, router, server, services}
import gleam/option.{None}
import snippets/request_context/context.{MyContext}
import snippets/request_context/routes.{my_router}
import snippets/request_context/services.{my_services}

pub fn main() {
  server()
  |> context(MyContext(request_id: "", user: None))
  |> services(my_services())
  |> router(my_router())
  |> listen(3000)
}
