//// Doc comment example: dream/servers/mist/server.services, the entry point.

import dream/servers/mist/server.{listen, router, server, services}
import snippets/shared_services/routes.{my_router}
import snippets/shared_services/services.{initialize_services}

pub fn main() {
  server()
  |> services(initialize_services())
  |> router(my_router())
  |> listen(3000)
}
