//// Starts the parts of the app that run next to the server: the job table
//// and a supervisor with the job worker.

import gleam/erlang/process.{
  type Subject, named_subject, new_name, new_subject, receive, receive_forever,
  send, spawn,
}
import gleam/otp/static_supervisor.{OneForOne, add} as supervisor
import gleam/result.{flatten, map, map_error, replace_error, try}
import gleam/string.{inspect}
import job_table
import job_worker.{type Settings, supervised}
import services.{type Services, Services}

/// The running worker, its shared services and the channel used to request shutdown.
pub type App {
  /// Build the handle returned after startup.
  App(services: Services, stop: Subject(Nil))
}

/// Starts the owner process of the app and waits for its services. The
/// owner makes the job table, named after `name`, and starts the
/// supervisor, so the table and the supervisor live as long as the owner.
///
/// ```gleam
/// import app.{start}
///
/// pub fn preview(settings) {
///   start("Alex", settings)
/// }
/// ```
pub fn start(name: String, settings: Settings) -> Result(App, String) {
  let reply = new_subject()
  spawn(fn() { run_owner(name, settings, reply) })
  receive(reply, within: 5000)
  |> replace_error("The app did not start in 5 seconds")
  |> flatten
}

/// Ends the owner process. Its supervisor and the job table end with it.
///
/// ```gleam
/// import app.{stop}
///
/// pub fn preview(app) {
///   stop(app)
/// }
/// ```
pub fn stop(app: App) -> Nil {
  send(app.stop, Nil)
}

fn run_owner(
  name: String,
  settings: Settings,
  reply: Subject(Result(App, String)),
) -> Nil {
  case start_services(name, settings) {
    Ok(services) -> {
      let stop = new_subject()
      send(reply, Ok(App(services:, stop:)))
      receive_forever(stop)
    }
    Error(message) -> send(reply, Error(message))
  }
}

fn start_services(
  name: String,
  settings: Settings,
) -> Result(Services, String) {
  use table <- try(job_table.new(name) |> map_error(inspect))
  let worker_name = new_name("job_worker")
  use _supervisor <- map(
    supervisor.new(OneForOne)
    |> add(supervised(worker_name, table, settings))
    |> supervisor.start
    |> map_error(inspect),
  )
  Services(worker: named_subject(worker_name), table:)
}
