//// main.gleam
////
//// The simplest possible Dream application.
//// The routes live in routes.gleam, and this file starts the server.

import dream/servers/mist/server.{bind, listen, router, server}
import routes.{app_router}

/// Main entry point - sets up and starts the server
pub fn main() {
  server()
  |> router(app_router())
  |> bind("localhost")
  |> listen(3000)
}
