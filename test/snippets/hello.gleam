//// README: A Quick Example, the entry point.
////
//// Starts the smallest useful Dream server with the route table from
//// `hello/router`.

import dream/servers/mist/server.{bind, listen, router, server}
import snippets/hello/routes.{app_router}

pub fn main() {
  server()
  |> router(app_router())
  |> bind("localhost")
  |> listen(3000)
}
