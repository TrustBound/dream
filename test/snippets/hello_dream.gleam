//// Quickstart: the server file that the quickstart builds and explains.

import dream/servers/mist/server.{bind, listen, router, server}
import snippets/hello_dream/routes.{create_app_router}

pub fn main() {
  server()
  |> router(create_app_router())
  |> bind("localhost")
  |> listen(3000)
}
