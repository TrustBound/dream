//// Lesson 1: Hello World. The server file that starts the app.

import dream/servers/mist/server.{bind, listen, router, server}
import snippets/hello_world/routes.{create_app_router}

pub fn main() {
  server()
  |> router(create_app_router())
  |> bind("localhost")
  |> listen(3000)
}
