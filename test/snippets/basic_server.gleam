//// Doc comment example: dream/servers/mist/server.server, simple example, the
//// entry point.

import dream/servers/mist/server.{listen, router, server}
import snippets/basic_server/routes.{my_router}

pub fn main() {
  server()
  |> router(my_router())
  |> listen(3000)
}
