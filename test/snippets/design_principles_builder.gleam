//// Design principles: the builder pattern
////
//// Each step takes the server configuration and returns a new one. The last
//// step starts the server.

import dream/servers/mist/server.{bind, listen, max_body_size, router, server}
import snippets/design_principles_builder/routes.{create_router}

pub fn configure_server() {
  server()
  |> router(create_router())
  |> bind("localhost")
  |> max_body_size(1_000_000)
}

pub fn main() {
  configure_server()
  |> listen(3000)
}
