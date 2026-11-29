//// Doc comment example: dream/servers/mist/server.listen, the entry point.

import dream/servers/mist/server.{listen, router, server, services}
import snippets/greeter/routes.{create_router}
import snippets/greeter/services.{initialize_services}

pub fn main() {
  server()
  |> services(initialize_services())
  |> router(create_router())
  |> listen(3000)
}
