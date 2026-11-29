//// Custom context example - demonstrating authentication and authorization

import context.{AuthContext}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import gleam/io
import gleam/option
import routes.{create_router}
import services.{initialize_services}

pub fn main() {
  // Initialize services
  let app_services = initialize_services()

  // Start the server
  server()
  |> context(AuthContext(request_id: "", user: option.None))
  |> services(app_services)
  |> router(create_router())
  |> bind("localhost")
  |> listen(3001)

  io.println("Custom context example server listening on http://localhost:3001")
  io.println("Try:")
  io.println("  GET /                          - Public endpoint")
  io.println(
    "  GET /users/1/posts/2           - Requires auth (Bearer user-token)",
  )
  io.println(
    "  GET /admin                     - Requires admin (Bearer admin-token)",
  )
}
