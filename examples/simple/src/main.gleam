//// main.gleam

import dream/servers/mist/server.{bind, listen, router, server}
import routes.{create_router}

pub fn main() {
  server()
  |> router(create_router())
  |> bind("localhost")
  |> listen(3000)
}
