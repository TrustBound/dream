//// Example for the doc comment of `dream/dream.create`: the builder that
//// most applications use instead, the server.

import dream/servers/mist/server.{
  bind, context, max_body_size, router, server, services,
}
import snippets/builder_app/context.{MyContext}
import snippets/builder_app/routes.{my_router}
import snippets/builder_app/services.{MyServices}

pub fn create_server() {
  server()
  |> context(MyContext)
  |> services(MyServices)
  |> router(my_router())
  |> max_body_size(10_000_000)
  |> bind("0.0.0.0")
}
