//// Task App - Main entry point
////
//// Demonstrates Dream's clean architecture with:
//// - HTMX for dynamic UI
//// - Semantic, classless HTML
//// - Composable matcha templates
//// - Clean separation of concerns

import config.{load}
import context.{new}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import gleam/int.{to_string}
import gleam/io.{println}
import router.{create_router}
import services.{initialize}

/// Start the tasks application and listen for incoming requests.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  println("Loading configuration...")
  let assert Ok(config) = load()

  println("Initializing services...")
  let svc = initialize(config)

  println("Starting server on " <> config.host <> ":" <> to_string(config.port))

  let assert Ok(Nil) =
    server()
    |> context(new())
    |> services(svc)
    |> router(create_router())
    |> bind(config.host)
    |> listen(config.port)
}
