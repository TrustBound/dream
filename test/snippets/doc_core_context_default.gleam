//// Example for the `dream/context` module doc: the default context.

import dream/servers/mist/server.{listen, router, server}

pub fn start(my_router) {
  server()
  |> router(my_router)
  |> listen(3000)
}
