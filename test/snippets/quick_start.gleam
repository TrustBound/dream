//// Doc comment example: dream/servers/mist/server, module "Quick Start", the entry
//// point.

import dream/servers/mist/server.{listen, router, server}
import snippets/quick_start/routes.{create_router}

pub fn main() {
  server()
  |> router(create_router())
  |> listen(3000)
}
