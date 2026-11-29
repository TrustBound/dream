//// Example for the doc comment of `dream/dream.get_router`.

import dream/context.{type EmptyContext}
import dream/dream
import dream/router.{type EmptyServices, type Router}
import dream/servers/mist/server.{router, server}
import snippets/doc_core_dream/routes.{my_router}

pub fn configured_router() -> Router(EmptyContext, EmptyServices) {
  let app = server() |> router(my_router())
  // Returns the router; before router(), get_router returns NoRouter
  dream.get_router(app)
}
