//// Starts the parcels app on port 3000: `gleam run -m parcels/main`.
//// It needs `CARRIER_TOKEN`.

import dream/context.{EmptyContext}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import parcels/router.{create_router}
import parcels/services.{initialize_services}

/// Start the parcels application and listen for incoming requests.
///
/// ```gleam
/// import parcels/main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  let assert Ok(app_services) = initialize_services()
  let assert Ok(Nil) =
    server()
    |> context(EmptyContext)
    |> services(app_services)
    |> router(create_router())
    |> bind("localhost")
    |> listen(3000)
}
