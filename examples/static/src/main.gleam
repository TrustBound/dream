//// Start the static server and connect its routes to the application services.

import dream/servers/mist/server.{bind, listen, router, server}
import gleam/io.{println}
import router.{create_router}
import simplifile.{current_directory, describe_error, is_directory}

/// Start the static application and listen for incoming requests.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() {
  log_working_directory()
  print_directory_status("./public")
  print_directory_status("./assets")

  let router_instance = create_router()

  println("=== STARTING SERVER ON PORT 3000 ===")

  let assert Ok(Nil) =
    server()
    |> router(router_instance)
    |> bind("localhost")
    |> listen(3000)
}

fn log_working_directory() -> Nil {
  case current_directory() {
    Ok(dir) -> println("Server starting from: " <> dir)
    Error(reason) ->
      println(
        "Cannot determine the working directory. " <> describe_error(reason),
      )
  }
}

fn print_directory_status(path: String) -> Nil {
  case is_directory(path) {
    Ok(True) -> println("✓ " <> path <> " exists")
    Ok(False) -> println("✗ " <> path <> " NOT FOUND")
    Error(reason) -> println("✗ " <> path <> " " <> describe_error(reason))
  }
}
