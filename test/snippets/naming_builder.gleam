//// Naming conventions: Configuration (Builder Pattern Exception)
////
//// The server builder uses short verbs such as `bind` and `listen`, because
//// the builder gives the context.

import dream/servers/mist/server.{bind, listen_with_handle, router, server}
import snippets/naming_builder/routes.{app_router}

pub fn start(port: Int) {
  server()
  |> router(app_router())
  |> bind("localhost")
  |> listen_with_handle(port)
}
