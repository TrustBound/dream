//// Deployment guide: health check, router and server
////
//// Shown in excerpts in docs/guides/deployment.md.

import dream/servers/mist/server.{bind, listen, router, server, services}
import snippets/deployment_guide_app/routes.{create_router}
import snippets/deployment_guide_app/services.{type Services}

pub fn create_server(app_services: Services) {
  server()
  |> services(app_services)
  |> router(create_router())
  // Listen on all interfaces
  |> bind("0.0.0.0")
}

pub fn start_server(app_services: Services, port: Int) {
  create_server(app_services)
  |> listen(port)
}
