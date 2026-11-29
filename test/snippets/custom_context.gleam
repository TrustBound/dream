//// Doc comment example: dream/servers/mist/server, module "Custom Context
//// and Services", the entry point.

import dream/servers/mist/server.{context, listen, router, server, services}
import gleam/option.{None}
import snippets/custom_context/context.{MyContext, empty_session}
import snippets/custom_context/routes.{create_router}
import snippets/custom_context/services.{initialize_services}

pub fn main() {
  server()
  |> context(MyContext(request_id: "", user: None, session: empty_session()))
  |> services(initialize_services())
  |> router(create_router())
  |> listen(3000)
}
