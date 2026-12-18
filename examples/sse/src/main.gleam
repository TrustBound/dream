import dream/context.{EmptyContext}
import dream/servers/mist/server.{context, listen, router, server, services}
import router
import services

pub fn main() {
  let app_services = services.initialize()

  let assert Ok(Nil) =
    server()
    |> context(EmptyContext)
    |> services(app_services)
    |> router(router.create())
    |> listen(8081)
}
