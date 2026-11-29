//// Doc comment example: dream/servers/mist/server.bind, the entry point.

import dream/servers/mist/server.{bind, listen, router, server, services}
import snippets/local_only/routes.{my_router}
import snippets/local_only/services.{my_services}

pub fn main() {
  // Only accept local connections
  server()
  |> services(my_services())
  |> router(my_router())
  |> bind("localhost")
  |> listen(3000)
}
