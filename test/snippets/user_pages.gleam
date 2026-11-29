//// Doc comment example: dream/servers/mist/server.router, the entry point.

import dream/servers/mist/server.{context, listen, router, server, services}
import snippets/user_pages/context.{MyContext}
import snippets/user_pages/routes.{create_router}
import snippets/user_pages/services.{initialize_services}

pub fn main() {
  server()
  |> context(MyContext(request_id: ""))
  |> services(initialize_services())
  |> router(create_router())
  |> listen(3000)
}
