//// Start the websocket chat server and connect its routes to the application services.

import dream/context.{EmptyContext}
import dream/servers/mist/server.{context, listen, router, server, services}
import router.{create}
import services.{initialize}

/// Application entry point
///
/// Initializes services and starts the Dream server.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  let app_services = initialize()

  let assert Ok(Nil) =
    server()
    |> context(EmptyContext)
    |> services(app_services)
    |> router(create())
    |> listen(8080)
}
