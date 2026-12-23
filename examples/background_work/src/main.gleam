//// An app that runs jobs in the background.
////
//// Run it with `gleam run -m main`, then:
////
////   curl -i -X POST --data 'one two three' http://localhost:3000/jobs
////   curl -i http://localhost:3000/jobs/1

import app.{start}
import dream/servers/mist/server.{bind, listen}
import gleam/io.{println, println_error}
import job_worker.{Settings}
import report.{summarise}
import router.{create_router}
import services.{type Services}

/// Start the background work application and listen for incoming requests.
///
/// ```gleam
/// import main.{main}
///
/// pub fn start_example() {
///   main()
/// }
/// ```
pub fn main() -> Nil {
  let settings =
    Settings(
      run_job: summarise,
      max_queued: 100,
      job_timeout: 30_000,
      cleanup_interval: 60_000,
      log: println,
    )
  // The job worker starts before the server, so the first request finds it
  case start("jobs", settings) {
    Ok(started) -> start_server(started.services)
    Error(message) -> println_error("The app did not start: " <> message)
  }
}

fn start_server(services: Services) -> Nil {
  let assert Ok(Nil) =
    server.server()
    |> server.services(services)
    |> server.router(create_router())
    |> bind("localhost")
    |> listen(3000)
  Nil
}
