//// Doc comment example: dream/servers/mist/server.server, with context
//// and services, the entry point.

import dream/servers/mist/server.{context, listen, router, server, services}
import gleam/option.{None}
import snippets/context_and_services/context.{MyContext}
import snippets/context_and_services/routes.{my_router}
import snippets/context_and_services/services.{my_services}

pub fn main() {
  server()
  |> context(MyContext(request_id: "", user: None))
  |> services(my_services())
  |> router(my_router())
  |> listen(3000)
}
