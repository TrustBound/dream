//// A rate limit for each client, counted in an ETS table.
////
//// Run it with `make run`, then send 11 requests:
////
////   for i in {1..11}; do curl -i http://localhost:3000/api; done

import clock.{SystemClock}
import dream/servers/mist/server.{bind, listen, router, server, services}
import gleam/io.{println_error}
import router.{create_router}
import services.{type Services, start_services}
import services/rate_limiter_service.{default_config}

/// Start the rate limiter application and listen for incoming requests.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() -> Nil {
  case start_services("rate_limit", default_config(), SystemClock) {
    Ok(app_services) -> start_server(app_services)
    Error(message) -> println_error("The app did not start: " <> message)
  }
}

fn start_server(app_services: Services) -> Nil {
  let assert Ok(Nil) =
    server()
    |> services(app_services)
    |> router(create_router())
    |> bind("localhost")
    |> listen(3000)
  Nil
}
