//// Dream vs Mist: read the id parameter in Dream, the entry point.

import dream/servers/mist/server.{listen, router, server, services}
import snippets/user_lookup/routes.{create_router}
import snippets/user_lookup/services.{initialize_services}

pub fn main() {
  server()
  |> services(initialize_services())
  |> router(create_router())
  |> listen(3000)
}
