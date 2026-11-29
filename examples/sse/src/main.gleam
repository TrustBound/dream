import dream/context.{EmptyContext}
import dream/servers/mist/server.{context, listen, router, server, services}
import routes.{create}
import services

pub fn main() {
  let app_services = services.initialize()

  server()
  |> context(EmptyContext)
  |> services(app_services)
  |> router(create())
  |> listen(8081)
}
