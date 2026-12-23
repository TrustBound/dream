//// Starts the example over HTTPS, for the HTTP/2 run of the integration
//// tests. It is the same server as `main`, plus `tls()` with the test
//// certificate that `integration/run-scenarios.sh` writes.

import dream/servers/mist/server.{bind, listen, router, server, tls}
import gleam/io.{println}
import router.{create_router}
import simplifile.{current_directory, describe_error, is_directory}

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
    |> tls(
      certfile: "build/test_tls/cert.pem",
      keyfile: "build/test_tls/key.pem",
    )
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
