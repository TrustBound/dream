//// Starts the links app: `gleam run -m links/main`. It reads its settings
//// from the environment and from `.env`, and stops at once when one is
//// missing or wrong.

import dream/context.{EmptyContext}
import dream/servers/mist/server.{
  bind, context, listen, router, server, services,
}
import gleam/io.{println, println_error}
import links/configuration.{type Configuration, describe, format_error, load}
import links/router.{create_router}
import links/services.{build_from_configuration}

/// Start the links application and listen for incoming requests.
///
/// ```gleam
/// import links/main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  case load() {
    Ok(settings) -> start(settings)
    Error(error) -> stop(format_error(error))
  }
}

fn start(settings: Configuration) {
  println("Starting with " <> describe(settings))
  let assert Ok(Nil) =
    server()
    |> context(EmptyContext)
    |> services(build_from_configuration(settings))
    |> router(create_router())
    |> bind("localhost")
    |> listen(settings.port)
}

/// Prints the reason on standard error, and stops the program with exit
/// status 1, so that the deployment sees the failure.
fn stop(reason: String) -> a {
  println_error("The links app cannot start: " <> reason)
  halt(1)
}

@external(erlang, "erlang", "halt")
fn halt(status: Int) -> a
