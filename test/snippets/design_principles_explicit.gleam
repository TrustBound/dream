//// Design principles: explicit configuration
////
//// main shows the services, the routes, the bind address and the port.

import dream/servers/mist/server.{bind, listen, router, server, services}
import snippets/design_principles_explicit/routes.{create_router}
import snippets/design_principles_explicit/services.{initialize_services}

pub fn main() {
  server()
  |> services(initialize_services())
  |> router(create_router())
  |> bind("localhost")
  |> listen(3000)
}
