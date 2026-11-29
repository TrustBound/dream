//// Dream vs Mist: hello world in Dream, the entry point.

import dream/servers/mist/server.{listen, router, server}
import snippets/home_page/routes.{create_router}

pub fn main() {
  server()
  |> router(create_router())
  |> listen(3000)
}
