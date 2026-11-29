//// Doc comment example: dream/servers/mist/server.max_body_size, the entry
//// point.

import dream/servers/mist/server.{
  listen, max_body_size, router, server, services,
}
import snippets/uploads/routes.{my_router}
import snippets/uploads/services.{my_services}

pub fn main() {
  // Limit request bodies to 10MB
  server()
  |> services(my_services())
  |> router(my_router())
  |> max_body_size(10_000_000)
  |> listen(3000)
}
