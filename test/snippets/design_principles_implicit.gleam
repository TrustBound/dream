//// Design principles: implicit configuration (what not to do)
////
//// main calls a start helper. The port, the bind address, the services and
//// the routes are all decided inside start, out of sight of main.

import dream/servers/mist/server.{bind, listen, router, server, services}
import snippets/design_principles_implicit/routes.{create_router}
import snippets/design_principles_implicit/services.{Services}

pub fn main() {
  start()
}

pub fn start() -> Nil {
  configure_server()
  |> listen(8080)
}

pub fn configure_server() {
  server()
  |> services(Services(database_url: "postgres://localhost/app"))
  |> router(create_router())
  |> bind("0.0.0.0")
}
