//// Starts the example over HTTPS, for the HTTP/2 run of the integration
//// tests. It is the same server as `main`, plus `tls()` with the test
//// certificate that `integration/run-scenarios.sh` writes.
//// Custom context example - demonstrating authentication and authorization

import context.{AuthContext}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services, tls,
}
import gleam/io.{println}
import gleam/option.{None}
import router.{create_router}
import services as app_services

pub fn main() {
  // Initialize services
  let app_services = app_services.initialize_services()

  // Start the server
  let assert Ok(Nil) =
    server()
    |> context(AuthContext(request_id: "", user: None))
    |> services(app_services)
    |> router(create_router())
    |> bind("localhost")
    |> tls(
      certfile: "build/test_tls/cert.pem",
      keyfile: "build/test_tls/key.pem",
    )
    |> listen(3001)

  println("Custom context example server listening on http://localhost:3001")
  println("Try:")
  println("  GET /                          - Public endpoint")
  println(
    "  GET /users/1/posts/2           - Requires auth (Bearer user-token)",
  )
  println(
    "  GET /admin                     - Requires admin (Bearer admin-token)",
  )
}
