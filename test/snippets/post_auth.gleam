//// Dream vs raw Mist: authentication with Dream, the entry point.

import dream/servers/mist/server.{context, listen, router, server, services}
import gleam/option.{None}
import snippets/post_auth/context.{Context}
import snippets/post_auth/routes.{create_router}
import snippets/post_auth/services.{initialize_services}

pub fn main() {
  server()
  |> context(Context(request_id: "", user: None))
  |> services(initialize_services())
  |> router(create_router())
  |> listen(3000)
}
