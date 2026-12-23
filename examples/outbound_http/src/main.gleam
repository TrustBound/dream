//// Starts the forecasts app on port 3000: `gleam run -m main`.

import dream/context.{EmptyContext}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import router.{create_router}
import services.{initialize_services}

/// Start the outbound http application and listen for incoming requests.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  let assert Ok(Nil) =
    server()
    |> context(EmptyContext)
    |> services(initialize_services())
    |> router(create_router())
    |> bind("localhost")
    |> listen(3000)
}
